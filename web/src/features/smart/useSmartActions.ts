import { useQueryClient } from '@tanstack/react-query';
import { useNavigate } from 'react-router-dom';
import type { SmartChange, SmartLift, SmartSubstitutes, SmartWorkout } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useExerciseMarks } from '../../prefs/exerciseMarks';
import { useNotice } from '../../ui/Notice';
import { moreSets, movedBy } from './smartRows';
import { planOf, type SmartChanges } from './useSmartWorkout';
import { t } from '../../text/text';

/** How often an exercise is recommended from now on; the word about it takes it back. */
function useMarks({ workout, change, putBack }: SmartChanges) {
  const { api } = useAuth();
  const { setMark } = useExerciseMarks();
  const notice = useNotice();

  /** The best stand-in for an exercise, or none of it where there is none. */
  const replaceWithBest = async (lift: SmartLift) => {
    const now = await change(() => null);
    if (now === null) return;
    const slot = { slot_id: lift.slot_id };
    const { exercises } = await api.post<SmartSubstitutes>('/v1/smart-workout/substitutes', {
      ...{ plan: now.plan, ...slot },
    });
    const best = exercises[0]?.exercise_id;
    const next: SmartChange =
      best === undefined
        ? { kind: 'remove', ...slot }
        : { kind: 'replace', ...slot, exercise_id: best };
    await change(() => next);
  };

  const mark = async (lift: SmartLift, as: 'less' | 'never', said: string) => {
    const before = workout;
    const undo = () => {
      if (as === 'never' && before !== null) putBack(before);
      void setMark(lift.exercise_id, null).catch((error: unknown) => notice.error(error));
    };
    try {
      await setMark(lift.exercise_id, as);
      if (as === 'never') await replaceWithBest(lift);
      notice.show(said, 'success', { label: t('Undo'), onClick: undo });
    } catch (error) {
      notice.error(error);
    }
  };
  return {
    /** Comes up less often from now on; this workout stays as it is. */
    less: (lift: SmartLift) =>
      void mark(lift, 'less', t('{name} will come up less often', { name: lift.name })),
    /** Never again, and another one in this workout at once. */
    never: (lift: SmartLift) =>
      void mark(lift, 'never', t("{name} won't be recommended again", { name: lift.name })),
  };
}

/** Everything the page does to the workout, each with a word about it where it is not seen. */
export function useSmartActions(changes: SmartChanges) {
  const { api } = useAuth();
  const notice = useNotice();
  const navigate = useNavigate();
  const client = useQueryClient();
  const marks = useMarks(changes);
  const { workout, change, putBack } = changes;
  const undo = (before: SmartWorkout | null) =>
    before === null ? undefined : { label: t('Undo'), onClick: () => putBack(before) };
  const fail = (error: unknown) => notice.error(error);

  const remove = async (lift: SmartLift) => {
    const before = workout;
    await change(() => ({ kind: 'remove', slot_id: lift.slot_id }));
    notice.show(t('{name} removed', { name: lift.name }), 'success', undo(before));
  };

  return {
    remove: (lift: SmartLift) => void remove(lift),
    sets: (lift: SmartLift, by: number) => void change(moreSets(lift.slot_id, by)),
    move: (lift: SmartLift, by: 1 | -1) => void change(movedBy(lift.slot_id, by)),
    replace: (lift: SmartLift, exerciseId: string) =>
      void change(() => ({ kind: 'replace', slot_id: lift.slot_id, exercise_id: exerciseId })),
    add: (exerciseId: string) => void change(() => ({ kind: 'add', exercise_id: exerciseId })),
    cardio: (choice: Extract<SmartChange, { kind: 'cardio' }>['choice']) =>
      void change(() => ({ kind: 'cardio', choice })),
    ...marks,
    save: () =>
      void planOf(changes)
        .then((plan) => api.post<{ routine_id: string }>('/v1/smart-workout/routine', { plan }))
        .then(({ routine_id: id }) => {
          void client.invalidateQueries({ queryKey: ['routines'] });
          notice.show(t('Saved to your routines'), 'success', {
            label: t('Open'),
            onClick: () => navigate(`/workouts/routines/${encodeURIComponent(id)}`),
          });
        }, fail),
  };
}

export type SmartActions = ReturnType<typeof useSmartActions>;
