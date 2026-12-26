import { useQueryClient } from '@tanstack/react-query';
import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { LiveWorkout } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useLive } from '../../live/liveContext';
import { liveKey } from '../../live/liveStores';
import { useTrainingChanged } from '../../live/start/useTrainingChanged';
import { useWorkoutEnd } from '../../live/useWorkoutEnd';
import { useNotice } from '../../ui/Notice';

/** Pausing, finishing and discarding the workout, one at a time. */
export function useWorkoutSteps(workout: LiveWorkout) {
  const { api } = useAuth();
  const { rest, clocks } = useLive();
  const { id } = workout;
  const queryClient = useQueryClient();
  const navigate = useNavigate();
  const notice = useNotice();
  const changed = useTrainingChanged();
  const end = useWorkoutEnd();
  const [busy, setBusy] = useState(false);
  const paused = workout.paused_at !== null;
  // Paused here or on the phone: the rest and the cardio stand still with the workout.
  useEffect(() => {
    for (const clock of [rest, clocks]) {
      if (paused) clock.hold(id);
      else clock.release(id);
    }
  }, [id, paused, rest, clocks]);
  const run = (work: () => Promise<void>) => {
    setBusy(true);
    work()
      .catch((error: unknown) => notice.error(error))
      .finally(() => setBusy(false));
  };
  return {
    busy,
    pause: () =>
      run(async () => {
        const step = paused ? 'resume' : 'pause';
        await api.post(`/v1/workouts/${encodeURIComponent(id)}/${step}`, {});
        await queryClient.invalidateQueries({ queryKey: liveKey(id) });
      }),
    finish: () =>
      run(async () => {
        await end.finish(id);
        clocks.forget(id);
        changed();
        navigate(`/progress/history/${encodeURIComponent(id)}`, {
          ...{ replace: true, state: { finished: true } },
        });
      }),
    discard: () =>
      run(async () => {
        await end.discard(id);
        clocks.forget(id);
        changed();
        navigate('/', { replace: true });
      }),
  };
}
