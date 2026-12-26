import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useEffect, useRef, useState } from 'react';
import type { LiveExercise, LiveWorkout, SheetChange, Workout } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { placeOf } from '../../../live/types';
import type { NoteActions } from '../../../notes/ExerciseNotes';
import { useNotice } from '../../../ui/Notice';
import { HeldRemovals } from './heldRemovals';
import { t } from '../../../text/text';

const sheetUrl = (id: string) => `/v1/workouts/${encodeURIComponent(id)}/sheet`;

/** Sends changes of the workout; every part of the page is read again after them. */
function useSend(id: string) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (change: SheetChange) =>
      // Kept alive: a removal goes also while the page is being left.
      api.request<LiveWorkout>('POST', `${sheetUrl(id)}/changes`, {
        ...{ body: { changes: [change] }, keepalive: true },
      }),
    onSuccess: () =>
      Promise.all(
        [['workout', id], ['workouts'], ['exercise-notes']].map((queryKey) =>
          queryClient.invalidateQueries({ queryKey }),
        ),
      ),
    onError: (error) => notice.error(error),
  }).mutateAsync;
}

/** Taking exercises out: gone from the page at once, sent when their Undo is over. */
function useRemovals(send: (exercise: LiveExercise) => Promise<unknown>) {
  const notice = useNotice();
  const [removed, setRemoved] = useState<ReadonlyMap<string, LiveExercise>>(new Map());
  const latest = useRef({ send, removed });
  useEffect(() => {
    latest.current = { send, removed };
  });
  const [show] = useState(
    () => (key: string) =>
      setRemoved((old) => new Map([...old].filter(([other]) => other !== key))),
  );
  const [held] = useState(
    () =>
      new HeldRemovals((key) => {
        const exercise = latest.current.removed.get(key);
        // Shown again once the page is read anew without it, or if it could not be removed.
        if (exercise) void latest.current.send(exercise).then(...both(() => show(key)));
      }),
  );
  useEffect(() => {
    const leave = () => document.visibilityState === 'hidden' && held.flush();
    document.addEventListener('visibilitychange', leave);
    return () => {
      document.removeEventListener('visibilitychange', leave);
      held.flush();
    };
  }, [held]);
  return {
    isRemoved: (key: string) => removed.has(key),
    remove: (exercise: LiveExercise, name: string) => {
      const { key } = exercise;
      setRemoved((old) => new Map([...old, [key, exercise]]));
      held.hold(key);
      notice.show(t('{name} removed', { name }), 'success', {
        label: t('Undo'),
        onClick: () => held.takeBack(key) && show(key),
      });
    },
  };
}

const both = (work: () => void) => [work, work] as const;

/** What can be changed about the exercises of a finished workout besides their sets. */
export interface SheetEdits {
  /** The exercises as they stand, those of a program day too; undefined until they are read. */
  exercises: readonly LiveExercise[] | undefined;
  /** The exercise a row or a slot of the workout is of. */
  of(place: { exercise_id: string; slot_id: string | null }): LiveExercise | undefined;
  isRemoved(key: string): boolean;
  skip(exercise: LiveExercise, skipped: boolean): void;
  reset(exercise: LiveExercise): void;
  remove(exercise: LiveExercise, name: string): void;
  notesOf(exercise: LiveExercise): NoteActions;
}

/** The exercises of a finished workout with what the app offers on each; null for one going on. */
export function useSheetEdits({ id, completed_at }: Workout): SheetEdits | null {
  const { api } = useAuth();
  const isFinished = completed_at !== null;
  const { data } = useQuery({
    queryKey: ['workout', id, 'sheet'],
    queryFn: () => api.get<LiveWorkout>(sheetUrl(id)),
    enabled: isFinished,
  });
  const send = useSend(id);
  const removals = useRemovals((exercise) =>
    send({ kind: 'remove_exercise', ...placeOf(exercise) }),
  );
  const exercises = data?.exercises;
  if (!isFinished) return null;
  const push = (change: SheetChange) => void send(change).catch(() => undefined);
  return {
    exercises,
    of: (place) =>
      exercises?.find(
        ({ exercise_id, slot_id }) =>
          exercise_id === place.exercise_id && slot_id === place.slot_id,
      ),
    ...removals,
    skip: (exercise, skipped) => push({ kind: 'skip_exercise', ...placeOf(exercise), skipped }),
    reset: (exercise) => push({ kind: 'reset_exercise', ...placeOf(exercise) }),
    notesOf: ({ exercise_id }) => ({
      save: (text, note_id) => push({ kind: 'save_note', exercise_id, note_id, text }),
      remove: (note_id) => push({ kind: 'delete_note', exercise_id, note_id }),
      order: (note_ids) => push({ kind: 'order_notes', exercise_id, note_ids }),
    }),
  };
}
