import { useQueryClient } from '@tanstack/react-query';
import { useCallback, useRef } from 'react';
import { useAuth } from '../../auth/AuthProvider';
import { settingsWith } from '../../cardio/settings';
import type { CardioSettings, CardioSettingsChange } from '../../cardio/types';
import { cardioSettingsKey } from '../../cardio/useCardio';
import { settingsQueryKey } from '../../prefs/PreferencesProvider';
import { useNotice } from '../../ui/Notice';

/** Changes the cardio settings: shown at once, sent one after another in the order made. */
export function useCardioEdit(): (change: CardioSettingsChange) => void {
  const { api } = useAuth();
  const client = useQueryClient();
  const notice = useNotice();
  const queue = useRef<Promise<void>>(Promise.resolve());
  const waiting = useRef(0);
  return useCallback(
    (change) => {
      void client.cancelQueries({ queryKey: cardioSettingsKey });
      client.setQueryData<CardioSettings>(
        cardioSettingsKey,
        (now) => now && settingsWith(now, change),
      );
      waiting.current += 1;
      queue.current = queue.current.then(async () => {
        try {
          const saved = await api.patch<CardioSettings>('/v1/cardio/settings', change);
          // An answer to an older change would take the newer ones back on the screen.
          if (waiting.current === 1) client.setQueryData(cardioSettingsKey, saved);
        } catch (error) {
          notice.error(error);
          await client.invalidateQueries({ queryKey: cardioSettingsKey });
        } finally {
          waiting.current -= 1;
        }
        await Promise.all([
          client.invalidateQueries({ queryKey: ['cardio', 'week'] }),
          client.invalidateQueries({ queryKey: settingsQueryKey }),
        ]);
      });
    },
    [api, client, notice],
  );
}
