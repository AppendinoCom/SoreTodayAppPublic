import type { Session, User } from '@supabase/supabase-js';
import { useQueryClient } from '@tanstack/react-query';
import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from 'react';
import { ApiClient, type TokenSource } from '../api/client';
import { withShownNames } from '../catalog/shownExercises';
import { authCallbackUrl, config } from '../config';
import { dropAllDrafts } from '../lib/draftStore';
import { dropCopies } from '../lib/keptCopy';
import { dropTypedSets } from '../live/outbox/typedSets';
import { forgetReturnTo } from './returnTo';
import { shouldDropAccountData } from './sessionChange';
import { isPassingAuthError, storedSession } from './storedSession';
import { explainAuthError, supabase, type OAuthProviderName } from './supabase';

/** The client a coach is currently managing; every API call then carries their id. */
export interface ActiveClient {
  userId: string;
  label: string;
  memberId: string;
}

interface AuthContextValue {
  ready: boolean;
  session: Session | null;
  user: User | null;
  api: ApiClient;
  activeClient: ActiveClient | null;
  setActiveClient: (client: ActiveClient | null) => void;
  sendEmailCode(email: string): Promise<void>;
  verifyEmailCode(email: string, code: string): Promise<void>;
  signInWithProvider(provider: OAuthProviderName): Promise<void>;
  signOut(): Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);
const ACTIVE_CLIENT_KEY = 'soretoday.activeClient';
const RENEWAL_PATIENCE_MS = 1500;

const tokens: TokenSource = {
  async accessToken() {
    if (!supabase) return null;
    const { data } = await supabase.auth.getSession();
    return data.session?.access_token ?? null;
  },
  async refresh() {
    if (!supabase) return null;
    const { data, error } = await supabase.auth.refreshSession();
    return error ? null : (data.session?.access_token ?? null);
  },
};

function storedClient(): ActiveClient | null {
  try {
    const raw = window.localStorage.getItem(ACTIVE_CLIENT_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as Partial<ActiveClient>;
    if (
      typeof parsed.userId !== 'string' ||
      typeof parsed.label !== 'string' ||
      typeof parsed.memberId !== 'string'
    )
      return null;
    return { userId: parsed.userId, label: parsed.label, memberId: parsed.memberId };
  } catch {
    return null;
  }
}

function storedClientOwner(): string | null {
  try {
    const raw = window.localStorage.getItem(ACTIVE_CLIENT_KEY);
    if (!raw) return null;
    const owner = (JSON.parse(raw) as { ownerId?: unknown }).ownerId;
    return typeof owner === 'string' ? owner : null;
  } catch {
    return null;
  }
}

function useSupabaseSession(): { ready: boolean; session: Session | null } {
  const [ready, setReady] = useState(false);
  const [session, setSession] = useState<Session | null>(null);
  useEffect(() => {
    if (!supabase) {
      setReady(true);
      return;
    }
    let active = true;
    const settle = (next: Session | null) => {
      if (!active) return;
      setSession(next);
      setReady(true);
    };
    // A sign-in that ran out is renewed first. Without a signal that takes long and fails, and
    // the lifter is still signed in: only the server can say otherwise.
    const early = setTimeout(() => {
      const kept = storedSession(window.localStorage);
      if (kept) settle(kept);
    }, RENEWAL_PATIENCE_MS);
    void supabase.auth.getSession().then(({ data: { session: known }, error }) => {
      clearTimeout(early);
      settle(known ?? (isPassingAuthError(error) ? storedSession(window.localStorage) : null));
    });
    const { data } = supabase.auth.onAuthStateChange((event, next) => {
      // The first word is for the read above: without a signal it says "none" of a sign-in it
      // could only not renew.
      if (event !== 'INITIAL_SESSION' || next !== null) setSession(next);
    });
    return () => {
      active = false;
      clearTimeout(early);
      data.subscription.unsubscribe();
    };
  }, []);
  return { ready, session };
}

function authActions(
  setActiveClient: (client: ActiveClient | null) => void,
  onSignOut: () => void,
) {
  return {
    async sendEmailCode(email: string) {
      if (!supabase) throw new Error(explainAuthError('not configured', 'send'));
      const { error } = await supabase.auth.signInWithOtp({ email });
      if (error) throw new Error(explainAuthError(error, 'send'));
    },
    async verifyEmailCode(email: string, code: string) {
      if (!supabase) throw new Error(explainAuthError('not configured', 'code'));
      const { error } = await supabase.auth.verifyOtp({ email, token: code, type: 'email' });
      if (error) throw new Error(explainAuthError(error, 'code'));
    },
    async signInWithProvider(provider: OAuthProviderName) {
      if (!supabase) throw new Error(explainAuthError('not configured', 'oauth'));
      const { error } = await supabase.auth.signInWithOAuth({
        provider,
        options: { redirectTo: authCallbackUrl() },
      });
      if (error) throw new Error(explainAuthError(error, 'oauth'));
    },
    async signOut() {
      forgetReturnTo(window.location.pathname + window.location.search);
      setActiveClient(null);
      onSignOut();
      if (!supabase) return;
      await supabase.auth.signOut({ scope: 'local' });
    },
  };
}

/** Drops the client mode and the cache when the account changes (see sessionChange.ts). */
function useDropOnAccountChange(ready: boolean, session: Session | null, drop: () => void) {
  const lastUser = useRef<string | null | undefined>(undefined);
  useEffect(() => {
    if (!ready) return;
    const user = session?.user.id ?? null;
    const dropNow = shouldDropAccountData({
      previousUser: lastUser.current,
      user,
      storedClientOwner: storedClientOwner(),
      hasStoredClient: storedClient() !== null,
    });
    lastUser.current = user;
    if (dropNow) drop();
  }, [drop, ready, session]);
}

/**
 * Signing out throws away the drafts, half-typed sets and copies kept in this browser. It waits
 * for the session to end: an editor that is open puts its draft away once more as it closes.
 */
function useDraftsUntilSignOut(session: Session | null): () => void {
  const leaving = useRef(false);
  useEffect(() => {
    if (session !== null || !leaving.current) return;
    leaving.current = false;
    dropAllDrafts(localStorage);
    dropTypedSets(localStorage);
    dropCopies(localStorage);
  }, [session]);
  return useCallback(() => {
    leaving.current = true;
  }, []);
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const queryClient = useQueryClient();
  const { ready, session } = useSupabaseSession();
  const [activeClient, setActiveClientState] = useState<ActiveClient | null>(() => storedClient());
  const api = useMemo(() => {
    const client = new ApiClient(config.apiBaseUrl, tokens, withShownNames);
    client.setClientId(storedClient()?.userId ?? null);
    return client;
  }, []);
  const clearActiveClient = useCallback(() => {
    api.setClientId(null);
    setActiveClientState(null);
    try {
      window.localStorage.removeItem(ACTIVE_CLIENT_KEY);
    } catch {
      // Storage can be unavailable; clearing in memory is enough.
    }
    queryClient.clear();
  }, [api, queryClient]);
  const setActiveClient = useCallback(
    (client: ActiveClient | null) => {
      if (client === null) {
        clearActiveClient();
        return;
      }
      api.setClientId(client.userId);
      setActiveClientState(client);
      try {
        window.localStorage.setItem(
          ACTIVE_CLIENT_KEY,
          JSON.stringify({ ...client, ownerId: session?.user.id ?? null }),
        );
      } catch {
        // Storage can be unavailable; the mode still works for this tab.
      }
      queryClient.clear();
    },
    [api, clearActiveClient, queryClient, session?.user.id],
  );
  useDropOnAccountChange(ready, session, clearActiveClient);
  const onSignOut = useDraftsUntilSignOut(session);
  const actions = useMemo(
    () => authActions(setActiveClient, onSignOut),
    [setActiveClient, onSignOut],
  );
  const value = useMemo<AuthContextValue>(
    () => ({
      ready,
      session,
      user: session?.user ?? null,
      api,
      activeClient,
      setActiveClient,
      ...actions,
    }),
    [actions, activeClient, api, ready, session, setActiveClient],
  );
  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

/** What is under it reads and writes for `client`, whoever the rest of the portal acts for. */
export function ActingFor({ client, children }: { client: ActiveClient; children: ReactNode }) {
  const auth = useAuth();
  const { userId, label, memberId } = client;
  const value = useMemo<AuthContextValue>(
    () => ({
      ...auth,
      api: auth.api.forClient(userId),
      activeClient: { userId, label, memberId },
    }),
    [auth, userId, label, memberId],
  );
  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthContextValue {
  const context = useContext(AuthContext);
  if (!context) throw new Error('useAuth must be used inside AuthProvider');
  return context;
}
