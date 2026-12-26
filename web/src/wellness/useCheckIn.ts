import { useMutation, useQueryClient } from '@tanstack/react-query';
import type { CheckInAnswers, WellnessDay } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { usePreferences } from '../prefs/PreferencesProvider';
import { useNotice } from '../ui/Notice';
import { skippedDays, skippedWith } from './checkInDraft';

const SKIPPED = 'checkInSkipped';

/** Keeps the answers of a day; its scores follow once the phone has worked them out again. */
export function useSaveCheckIn(day: string, onSaved: () => void) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (answers: CheckInAnswers) =>
      api.put<WellnessDay>(`/v1/wellness/check-ins/${day}`, answers),
    onSuccess: async () => {
      await Promise.all(
        [['wellness'], ['wellness-tonight'], ['sync-overview']].map((queryKey) =>
          queryClient.invalidateQueries({ queryKey }),
        ),
      );
      onSaved();
    },
    onError: (error) => notice.error(error),
  });
}

/** Whether the check-in is asked for on a day, and putting the question away for it. */
export function useCheckInAsk(day: string) {
  const { activeClient } = useAuth();
  const { raw, prefs, update } = usePreferences();
  const skipped = skippedDays(raw[SKIPPED]);
  return {
    isAsked:
      activeClient === null && prefs.wellnessActive && prefs.dailyCheckIn && !skipped.includes(day),
    skip: () => void update({ [SKIPPED]: skippedWith(skipped, day) }),
  };
}
