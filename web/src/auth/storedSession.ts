import { isAuthRetryableFetchError, type Session } from '@supabase/supabase-js';
import { config } from '../config';

/** Where supabase-js keeps the session: `sb-<first label of the host>-auth-token`. */
export const sessionKey = (supabaseUrl: string): string =>
  `sb-${new URL(supabaseUrl).hostname.split('.')[0]}-auth-token`;

/** The session of the last sign-in as it lies in the browser, run out or not. */
export function storedSession(
  storage: Pick<Storage, 'getItem'>,
  supabaseUrl: string = config.supabaseUrl,
): Session | null {
  try {
    const stored = JSON.parse(storage.getItem(sessionKey(supabaseUrl)) ?? 'null') as Session | null;
    return typeof stored?.user?.id === 'string' && stored.refresh_token ? stored : null;
  } catch {
    return null;
  }
}

/** The sign-in service could not be reached; it did not say the session is over. */
export const isPassingAuthError = (error: unknown): boolean => isAuthRetryableFetchError(error);
