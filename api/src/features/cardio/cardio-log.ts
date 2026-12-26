import { instantNow, liveRow, writeMoment, writeThrough } from '../../db/row-writer.js';
import type { RowWriter } from '../../db/row-writer.js';
import type { UserScope } from '../../db/user-scope.js';
import { entryWorkout } from '../../engine/cardio/entry.js';
import {
  correctMetrics,
  spreadOverSession,
  type CardioMetrics,
} from '../../engine/cardio/metrics.js';
import { modalityOf, type ModalityId } from '../../engine/cardio/modality.js';
import { ROW_DATA } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import type { CardioRepository, LoggedSetRow } from './cardio.repository.js';

export interface CardioEntryInput {
  activity: ModalityId;
  /** What another activity was; the workout's name. */
  name?: string | undefined;
  started_at: string;
  seconds: number;
  meters?: number | null | undefined;
  details?: CardioMetrics | null | undefined;
}

/** Details to set; null takes a field off. */
export type DetailsChange = { [K in keyof CardioMetrics]?: CardioMetrics[K] | null };

export interface CardioLogService {
  /** Logs a session done earlier as a finished workout of one set; says which workout. */
  add(userId: string, input: CardioEntryInput): Promise<{ workout_id: string }>;
  /**
   * Adds details to a logged exercise: to its set `setId`, or without one to the whole session,
   * the totals (calories, climb, lengths) on its last set. A null takes the field off. False
   * without such an exercise.
   */
  addDetails(
    userId: string,
    exerciseRowId: string,
    setId: string | null,
    details: DetailsChange,
  ): Promise<boolean>;
}

export interface CardioLogDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: CardioRepository;
  now: () => Date;
  newId: () => string;
}

/** The name the workout gets: the activity's, or what the lifter calls another one. */
function nameOf({ activity, name }: CardioEntryInput): string {
  if (activity !== 'other') return modalityOf(activity).name;
  const own = name?.trim() ?? '';
  if (own === '') throw new ApiError(400, 'name_missing', 'Name the activity');
  return own;
}

function rowsOf(deps: CardioLogDeps, input: CardioEntryInput) {
  const at = instantNow(deps.now);
  const id = deps.newId();
  const workout = entryWorkout(
    {
      modality: input.activity,
      start: input.started_at,
      seconds: input.seconds,
      meters: input.meters ?? null,
      metrics: input.details ?? null,
    },
    id,
    nameOf(input),
  );
  const exerciseId = deps.newId();
  const rows = [
    liveRow(
      'workouts',
      id,
      at,
      ROW_DATA.workouts.parse({
        started_at: workout.startedAt,
        completed_at: workout.completedAt,
        name: workout.name,
        plan: workout.plan,
      }),
    ),
    liveRow(
      'workout_exercises',
      exerciseId,
      at,
      ROW_DATA.workout_exercises.parse({
        workout_id: id,
        position: 0,
        exercise_id: workout.exerciseId,
        slot_id: workout.slotId,
      }),
    ),
    liveRow(
      'logged_sets',
      deps.newId(),
      at,
      ROW_DATA.logged_sets.parse({
        workout_exercise_id: exerciseId,
        type: 'working',
        set_index: 0,
        logged_at: workout.completedAt,
        ...workout.set,
      }),
    ),
  ];
  return { id, rows };
}

/** The sets that change, each with the details it takes. */
function detailsBySet(
  sets: readonly LoggedSetRow[],
  setId: string | null,
  details: DetailsChange,
): [LoggedSetRow, DetailsChange][] {
  if (setId === null) {
    const spread = spreadOverSession(details as CardioMetrics, sets.length);
    return sets.map((set, i) => [set, spread[i] ?? {}]);
  }
  return sets.filter((set) => set.id === setId).map((set) => [set, details]);
}

export function createCardioLogService(deps: CardioLogDeps): CardioLogService {
  const { scope, repository, writer, now } = deps;
  return {
    add: (userId, input) =>
      scope(userId, async (trx) => {
        const { id, rows } = rowsOf(deps, input);
        await writeThrough(writer, trx, userId, rows);
        return { workout_id: id };
      }),
    addDetails: (userId, exerciseRowId, setId, details) =>
      scope(userId, async (trx) => {
        const sets = await repository.setsOf(trx, exerciseRowId);
        const changes = detailsBySet(sets ?? [], setId, details);
        if (changes.length === 0) return false;
        const at = writeMoment(now, ...changes.map(([set]) => set.updatedAt));
        const rows = changes.map(([{ id, data }, own]) =>
          liveRow(
            'logged_sets',
            id,
            at,
            ROW_DATA.logged_sets.parse({
              ...data,
              cardio: correctMetrics(data.cardio as CardioMetrics | null, own),
              modified_at: at,
            }),
          ),
        );
        await writeThrough(writer, trx, userId, rows);
        return true;
      }),
  };
}
