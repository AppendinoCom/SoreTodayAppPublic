/**
 * The API's answers, trimmed for a language model: no sync bookkeeping, no empty fields. Only the
 * fields the tools read are typed here; the contract is api/openapi/openapi.json.
 */
import { percentWeights, type ApiPercentLoads } from './percent-weights.js';

export interface ApiSet {
  id: string;
  type: string;
  set_index: number;
  weight: number | null;
  weight_text: string | null;
  reps: number | null;
  seconds: number | null;
  meters: number | null;
  rir: number | null;
  logged_at: string;
}

export interface ApiWorkoutExercise {
  id: string;
  exercise_id: string;
  slot_id: string | null;
  skipped: boolean;
  /** Completed with planned sets left undone; absent from an older API. */
  completed_at?: string | null;
  /** Sets taken out of this workout, per set type; absent from an older API. */
  removed_sets?: Record<string, number[]> | null;
  sets: ApiSet[];
}

export interface ApiWorkout {
  id: string;
  name: string | null;
  started_at: string;
  completed_at: string | null;
  program_id: string | null;
  cycle: number | null;
  week_number: number | null;
  day_id: string | null;
  routine_id: string | null;
  /** The health store another app recorded it in, when imported; absent from an older API. */
  imported_from?: string | null;
  /** The lifter's note on the whole workout; absent from an older API. */
  note?: string | null;
  /** When the pause going on began; absent from an older API. */
  paused_at?: string | null;
  /** What the workout amounts to; its time leaves pauses out. */
  totals?: { duration_seconds: number | null };
  exercises: ApiWorkoutExercise[];
}

/** The time trained and whether the workout stands paused now. */
const timeOf = (workout: ApiWorkout) => ({
  duration_seconds: workout.totals?.duration_seconds ?? null,
  paused_since: workout.paused_at ?? null,
});

export interface ApiRoutine {
  id: string;
  name: string;
  sort_order: number;
  edited_at: string;
  folder_id?: string | null;
  document: { slots?: unknown[]; progression?: unknown } & Record<string, unknown>;
  /** What its planned percentages come to; only when it has some. */
  percent_loads?: ApiPercentLoads[];
}

/** The object without its null, undefined and empty-array fields. */
export function withoutEmpty<T extends Record<string, unknown>>(value: T): Partial<T> {
  return Object.fromEntries(
    Object.entries(value).filter(
      ([, v]) => v !== null && v !== undefined && !(Array.isArray(v) && v.length === 0),
    ),
  ) as Partial<T>;
}

export function compactSet(set: ApiSet) {
  return withoutEmpty({
    id: set.id,
    type: set.type,
    index: set.set_index,
    weight: set.weight,
    weight_text: set.weight_text,
    reps: set.reps,
    rir: set.rir,
    seconds: set.seconds,
    meters: set.meters,
  });
}

function programOf(workout: ApiWorkout) {
  return workout.program_id === null
    ? null
    : {
        program_id: workout.program_id,
        cycle: workout.cycle,
        week: workout.week_number,
        day_id: workout.day_id,
      };
}

/** A workout as one line of a list. */
export function workoutSummary(workout: ApiWorkout) {
  return withoutEmpty({
    id: workout.id,
    name: workout.name,
    started_at: workout.started_at,
    completed_at: workout.completed_at,
    program: programOf(workout),
    routine_id: workout.routine_id,
    imported_from: workout.imported_from ?? null,
    ...timeOf(workout),
    exercises: workout.exercises.length,
    work_sets: workout.exercises.flatMap((e) => e.sets).filter((s) => s.type !== 'warmup').length,
  });
}

/** A workout with everything logged in it. */
export function workoutDetail(workout: ApiWorkout) {
  return withoutEmpty({
    id: workout.id,
    name: workout.name,
    started_at: workout.started_at,
    completed_at: workout.completed_at,
    program: programOf(workout),
    routine_id: workout.routine_id,
    imported_from: workout.imported_from ?? null,
    note: workout.note ?? null,
    ...timeOf(workout),
    exercises: workout.exercises.map((exercise) =>
      withoutEmpty({
        workout_exercise_id: exercise.id,
        exercise_id: exercise.exercise_id,
        slot_id: exercise.slot_id,
        skipped: exercise.skipped || null,
        completed_early_at: exercise.completed_at ?? null,
        removed_sets: exercise.removed_sets ?? null,
        sets: exercise.sets.map(compactSet),
      }),
    ),
  });
}

export function routineSummary(routine: ApiRoutine) {
  return {
    id: routine.id,
    name: routine.name,
    slots: routine.document.slots?.length ?? 0,
    edited_at: routine.edited_at,
    ...(routine.folder_id ? { folder_id: routine.folder_id } : {}),
  };
}

export function routineDetail(routine: ApiRoutine) {
  const document = Object.entries(routine.document).filter(
    ([key]) => key !== 'id' && key !== 'name',
  );
  return {
    id: routine.id,
    name: routine.name,
    edited_at: routine.edited_at,
    ...(routine.folder_id ? { folder_id: routine.folder_id } : {}),
    ...Object.fromEntries(document),
    ...percentWeights(routine.percent_loads),
  };
}

export interface ApiPlannedSession {
  id: string;
  day: string;
  kind: 'strength' | 'cardio' | 'rest';
  sort_order: number;
  document: {
    title?: string;
    minutes?: number;
    reason?: string;
    strength?: Record<string, unknown>;
    cardio?: Record<string, unknown>;
    workoutId?: string;
    fixed?: boolean;
    activity?: Record<string, unknown>;
    seriesId?: string;
  } & Record<string, unknown>;
  created_at: string;
  edited_at: string;
}

/** An item of the weekly plan: its day, kind, place in the day and the details it has. */
export function plannedSession(session: ApiPlannedSession) {
  const { title, minutes, reason, strength, cardio, workoutId, fixed, activity, seriesId } =
    session.document;
  return withoutEmpty({
    id: session.id,
    day: session.day,
    kind: session.kind,
    order: session.sort_order,
    title,
    minutes,
    reason,
    strength,
    cardio,
    workout_id: workoutId,
    fixed: fixed === true ? true : undefined,
    activity,
    series_id: seriesId,
  });
}
