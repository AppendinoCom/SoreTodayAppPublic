import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useEffect, useState } from 'react';
import type { LoggedSet, Workout, WorkoutExercise, WorkoutSummary } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import type { ActivityFor } from '../../cardio/activityOf';
import { useActivityFor } from '../../cardio/useActivityFor';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { useNotice } from '../../ui/Notice';
import type { CardioTarget } from './cardioSet';
import type { PlannedExercise } from './plannedExercises';
import {
  detailsOf,
  isChanged,
  isValid,
  workoutChangeOf,
  type WorkoutDetails,
} from './workoutDetails';
import { t } from '../../text/text';

export function useWorkoutDetail(id: string) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const query = useQuery({
    queryKey: ['workout', id],
    queryFn: () => api.get<Workout>(`/v1/workouts/${id}`),
    enabled: id !== '',
  });
  const refresh = async () => {
    await queryClient.invalidateQueries({ queryKey: ['workout', id] });
    await queryClient.invalidateQueries({ queryKey: ['workouts'] });
    await queryClient.invalidateQueries({ queryKey: ['sync-overview'] });
  };
  return { api, queryClient, query, refresh };
}

/** What a finished workout came to; the page stands without it. */
export function useWorkoutSummary({ id, completed_at }: Workout) {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['workout', id, 'summary'],
    queryFn: () => api.get<WorkoutSummary>(`/v1/workouts/${encodeURIComponent(id)}/summary`),
    enabled: completed_at !== null,
  });
}

/** The details as they are typed; they start over with each workout. */
export function useWorkoutForm(workout: Workout | undefined) {
  const [typed, setTyped] = useState<WorkoutDetails | null>(null);
  useEffect(() => setTyped(null), [workout?.id]);
  const form = typed ?? (workout ? detailsOf(workout) : null);
  return {
    form,
    change: (part: Partial<WorkoutDetails>) => form && setTyped({ ...form, ...part }),
    reset: () => setTyped(null),
    ready:
      form !== null && workout !== undefined && isChanged(form, workout) && isValid(form, workout),
  };
}

export interface SetTargetState {
  mode: 'new';
  exerciseId: string;
  workoutExerciseId: string | null;
  /** The slot of the plan the first set of an exercise is for; the API finds it when left out. */
  slotId?: string;
}

export type WorkoutSetTarget =
  SetTargetState | { mode: 'edit'; set: LoggedSet; exerciseName: string };

/** Modal state and callbacks of the workout detail page. */
export function useWorkoutModals(nameOf: (id: string) => string, activityFor: ActivityFor) {
  const [pickerOpen, setPickerOpen] = useState(false);
  const [setTarget, setSetTarget] = useState<WorkoutSetTarget | null>(null);
  const [cardioTarget, setCardioTarget] = useState<CardioTarget | null>(null);
  const [deleteOpen, setDeleteOpen] = useState(false);
  const [sharing, setSharing] = useState(false);
  const logSet = (exerciseId: string, row?: WorkoutExercise, slotId?: string) => {
    const activity = activityFor(row ?? { exercise_id: exerciseId, sets: [] });
    const target = {
      ...{ mode: 'new' as const, exerciseId, workoutExerciseId: row?.id ?? null },
      ...(slotId !== undefined && { slotId }),
    };
    if (activity) setCardioTarget({ ...target, activity, exerciseName: nameOf(exerciseId) });
    else setSetTarget(target);
  };
  const pickExercise = (workout: Workout, exercise: { id: string }) => {
    setPickerOpen(false);
    logSet(
      exercise.id,
      workout.exercises.find((row) => row.exercise_id === exercise.id),
    );
  };
  const targetName =
    setTarget?.mode === 'edit'
      ? setTarget.exerciseName
      : setTarget
        ? nameOf(setTarget.exerciseId)
        : '';
  return {
    pickerOpen,
    setPickerOpen,
    setTarget,
    setSetTarget,
    deleteOpen,
    setDeleteOpen,
    sharing,
    setSharing,
    pickExercise,
    logPlanned: ({ exerciseId, slotId }: PlannedExercise) => logSet(exerciseId, undefined, slotId),
    targetName,
    cardioTarget,
    setCardioTarget,
    addToExercise: (row: WorkoutExercise) => logSet(row.exercise_id, row),
    editSet: (set: LoggedSet, exerciseName: string) =>
      setSetTarget({ mode: 'edit', set, exerciseName }),
  };
}

function useSaveDetails(
  workout: Workout | undefined,
  { form, reset }: ReturnType<typeof useWorkoutForm>,
  refresh: () => Promise<void>,
) {
  const { api } = useAuth();
  const notice = useNotice();
  return useMutation({
    mutationFn: () => {
      if (!workout || !form) throw new Error(t('The workout is not loaded yet'));
      return api.patch<Workout>(`/v1/workouts/${workout.id}`, workoutChangeOf(form, workout));
    },
    onSuccess: async () => {
      notice.show(t('Workout saved'));
      await refresh();
      reset();
    },
    onError: (error) => notice.error(error),
  });
}

export function useWorkoutLifecycleMutations(id: string, refresh: () => Promise<void>) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const finish = useMutation({
    mutationFn: () => api.post(`/v1/workouts/${id}/finish`, {}),
    onSuccess: async () => {
      notice.show(t('Workout finished'));
      await refresh();
    },
    onError: (error) => notice.error(error),
  });
  // Pause or resume a workout going on; the app shows it after its next sync (ADR 0006).
  const pause = useMutation({
    mutationFn: (step: 'pause' | 'resume') => api.post(`/v1/workouts/${id}/${step}`, {}),
    onSuccess: async (_, step) => {
      notice.show(step === 'pause' ? t('Workout paused') : t('Workout resumed'));
      await refresh();
    },
    onError: (error) => notice.error(error),
  });
  const reopen = useMutation({
    mutationFn: () => api.patch(`/v1/workouts/${id}`, { completed_at: null }),
    onSuccess: async () => {
      notice.show(t('Workout reopened'));
      await refresh();
    },
    onError: (error) => notice.error(error),
  });
  const removeSet = useMutation({
    mutationFn: (setId: string) => api.delete(`/v1/sets/${setId}`),
    onSuccess: async () => {
      notice.show(t('Set removed'));
      await refresh();
    },
    onError: (error) => notice.error(error),
  });
  const removeWorkout = useMutation({
    mutationFn: () => api.delete(`/v1/workouts/${id}`),
    onSuccess: async () => {
      notice.show(t('Workout deleted'));
      await queryClient.invalidateQueries({ queryKey: ['workouts'] });
      await queryClient.invalidateQueries({ queryKey: ['sync-overview'] });
    },
    onError: (error) => notice.error(error),
  });
  return { finish, pause, reopen, removeSet, removeWorkout };
}

/** Everything the workout detail page needs, in one hook. */
export function useWorkoutPage(id: string) {
  const catalog = useExerciseCatalog();
  const detail = useWorkoutDetail(id);
  const form = useWorkoutForm(detail.query.data);
  const saveDetails = useSaveDetails(detail.query.data, form, detail.refresh);
  const actions = { saveDetails, ...useWorkoutLifecycleMutations(id, detail.refresh) };
  const activityFor = useActivityFor(catalog);
  const modals = useWorkoutModals(catalog.nameOf, activityFor);
  return { ...detail, form, actions, modals, catalog, activityFor };
}
