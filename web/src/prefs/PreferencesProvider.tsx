import { useQuery, useQueryClient } from '@tanstack/react-query';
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
import type { JsonValue } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { keptKey, readCopy, writeCopy } from '../lib/keptCopy';
import { isTrainingPath } from '../live/kept/livePath';
import { useNotice } from '../ui/Notice';
import { parseAppPrefs, type AppPrefsWeb } from './appPrefs';

export interface SettingRow {
  key: string;
  value: JsonValue;
  updated_at: string;
}

interface SettingsResponse {
  settings: SettingRow[];
}

export type SettingChanges = Record<string, JsonValue | null>;

interface PreferencesValue {
  raw: Record<string, JsonValue>;
  prefs: AppPrefsWeb;
  loading: boolean;
  error: unknown;
  saving: number;
  update: (changes: SettingChanges) => Promise<void>;
  refetch: () => Promise<unknown>;
}

const PreferencesContext = createContext<PreferencesValue | null>(null);
export const settingsQueryKey = ['settings'] as const;

function rowsToMap(rows: SettingRow[]): Record<string, JsonValue> {
  return Object.fromEntries(rows.map((row) => [row.key, row.value]));
}

/**
 * The settings as the server gives them. The page of a workout in progress starts from the copy
 * of this browser, so it opens in a gym without a signal too.
 */
function useSettingsQuery() {
  const { api, user, activeClient } = useAuth();
  const isOwn = user !== null && activeClient === null;
  const key = isOwn ? keptKey(user.id, 'settings') : null;
  const query = useQuery({
    queryKey: settingsQueryKey,
    queryFn: () => api.get<SettingsResponse>('/v1/settings'),
    staleTime: 15_000,
    initialData: () =>
      key !== null && isTrainingPath(window.location.pathname)
        ? (readCopy<SettingsResponse>(localStorage, key) ?? undefined)
        : undefined,
    initialDataUpdatedAt: 1,
  });
  const { data } = query;
  useEffect(() => {
    if (key !== null && data) writeCopy(localStorage, key, data);
  }, [data, key]);
  return query;
}

export function PreferencesProvider({ children }: { children: ReactNode }) {
  const { api } = useAuth();
  const notice = useNotice();
  const queryClient = useQueryClient();
  const queue = useRef<Promise<void>>(Promise.resolve());
  const [saving, setSaving] = useState(0);
  const query = useSettingsQuery();

  const update = useCallback(
    (changes: SettingChanges) => {
      const current = queryClient.getQueryData<SettingsResponse>(settingsQueryKey) ?? {
        settings: [],
      };
      const next = new Map(current.settings.map((row) => [row.key, row]));
      const stamp = new Date().toISOString();
      for (const [key, value] of Object.entries(changes)) {
        if (value === null) next.delete(key);
        else next.set(key, { key, value, updated_at: stamp });
      }
      queryClient.setQueryData<SettingsResponse>(settingsQueryKey, {
        settings: [...next.values()],
      });
      setSaving((count) => count + 1);
      const run = queue.current.then(async () => {
        try {
          const response = await api.patch<SettingsResponse>('/v1/settings', { changes });
          queryClient.setQueryData(settingsQueryKey, response);
          await queryClient.invalidateQueries({ queryKey: ['sync-overview'] });
        } catch (error) {
          notice.error(error);
          await queryClient.invalidateQueries({ queryKey: settingsQueryKey });
        } finally {
          setSaving((count) => Math.max(0, count - 1));
        }
      });
      queue.current = run;
      return run;
    },
    [api, notice, queryClient],
  );

  const value = useMemo<PreferencesValue>(() => {
    const rows = query.data?.settings ?? [];
    const raw = rowsToMap(rows);
    return {
      raw,
      prefs: parseAppPrefs(raw),
      loading: query.isPending,
      // With a copy at hand the page works on; the workout says it is waiting for the server.
      error: query.data ? null : query.error,
      saving,
      update,
      refetch: () => query.refetch(),
    };
  }, [query.data, query.error, query.isPending, query.refetch, saving, update]);

  return <PreferencesContext.Provider value={value}>{children}</PreferencesContext.Provider>;
}

export function usePreferences(): PreferencesValue {
  const value = useContext(PreferencesContext);
  if (!value) throw new Error('usePreferences must be used inside PreferencesProvider');
  return value;
}
