import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import type { Workout } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { cardioLogRequest, type CardioLogForm } from '../cardio/cardioLog';
import type { NewCardioSession } from '../cardio/types';
import { useCardioCatalogue } from '../cardio/useCardio';
import { usePreferences } from '../prefs/PreferencesProvider';
import { useNotice } from '../ui/Notice';
import {
  blankForms,
  changedForms,
  type PastForms,
  type PastKind,
  type PastOpening,
} from './pastForms';
import { pastWorkoutRequest, type PastWorkoutForm, type PastWorkoutRequest } from './pastWorkout';
import { t } from '../text/text';

type PastRequest = PastWorkoutRequest | { session: NewCardioSession };

type OnDone = (workoutId: string, kind: PastKind) => void;

function useSave(onDone: OnDone) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: async (request: PastRequest): Promise<string> => {
      if ('start' in request) return (await api.post<Workout>('/v1/workouts', request.start)).id;
      const saved = await api.post<{ workout_id: string }>('/v1/cardio/log', request.session);
      return saved.workout_id;
    },
    onSuccess: async (id, request) => {
      notice.show('start' in request ? t('Workout logged') : t('Session logged'));
      await Promise.all(
        [['workouts'], ['cardio'], ['weekly-cardio']].map((queryKey) =>
          queryClient.invalidateQueries({ queryKey }),
        ),
      );
      onDone(id, 'start' in request ? 'lifting' : 'cardio');
    },
    onError: (error) => notice.error(error),
  });
}

/** Logging a workout done earlier, of lifting or of cardio; `forms` is null while it is closed. */
export function useLogPast(opening: PastOpening, onDone: OnDone) {
  const { prefs } = usePreferences();
  const catalogue = useCardioCatalogue();
  const [forms, setForms] = useState<PastForms | null>(null);
  const [tried, setTried] = useState(false);
  const activities = catalogue.data?.activities ?? [];
  const save = useSave((id, kind) => {
    setForms(null);
    onDone(id, kind);
  });
  const requestOf = ({ kind, lifting, cardio }: PastForms): PastRequest | { error: string } => {
    if (kind === 'lifting') return pastWorkoutRequest(lifting, new Date());
    const activity = activities.find(({ id }) => id === cardio.activity);
    if (!activity) return { error: t('The activities are still loading.') };
    return cardioLogRequest(cardio, activity, prefs.distanceUnit, new Date());
  };
  const request = forms && requestOf(forms);
  const error = request && 'error' in request ? request.error : null;
  return {
    ...{ forms, activities, saving: save.isPending },
    // A form just opened is not wrong yet; it says what it lacks once it is sent.
    error: tried ? error : null,
    open: () => {
      setTried(false);
      setForms(blankForms(opening, new Date()));
    },
    close: () => setForms(null),
    setKind: (kind: PastKind) => {
      setTried(false);
      setForms((old) => old && { ...old, kind });
    },
    setLifting: (change: Partial<PastWorkoutForm>) =>
      setForms((old) => old && changedForms(old, { lifting: change }, new Date())),
    setCardio: (change: Partial<CardioLogForm>) =>
      setForms((old) => old && changedForms(old, { cardio: change }, new Date())),
    submit: () => {
      setTried(true);
      if (request && !('error' in request)) save.mutate(request);
    },
  };
}
