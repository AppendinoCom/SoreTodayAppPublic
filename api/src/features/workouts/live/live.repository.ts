import type { UserTransaction } from '../../../db/user-scope.js';
import { isRecord } from '../../../engine/plan/program-day.js';
import type { TrainedEarlier } from '../../../engine/workout/weekly-progress.js';
import type { DoneSet } from '../../../engine/workout/sheet-types.js';
import { decodeRow, type DecodedRow } from '../../../model/decode.js';

/** An exercise as an earlier workout has it, with its sets. */
export interface EarlierExercise extends TrainedEarlier {
  exerciseId: string;
  slotId: string | null;
  /** The workout was made lighter for the day's Readiness. */
  madeLighter: boolean;
  sets: DoneSet[];
}

/** What a workout in progress needs of the log beyond its own rows. */
export interface LiveWorkoutRepository {
  /** The workout started last at or after `since` that is not finished; null without one. */
  latestOpen(trx: UserTransaction, since: string): Promise<DecodedRow<'workouts'> | null>;
  /** The unfinished workout of a program day, the latest; null without one. */
  openOfDay(
    trx: UserTransaction,
    day: { program_id: string; cycle: number; week_number: number; day_id: string },
  ): Promise<DecodedRow<'workouts'> | null>;
  /** These exercises in the workouts started before `before`, the earliest first. */
  earlier(
    trx: UserTransaction,
    exerciseIds: readonly string[],
    before: { startedAt: string; workoutId: string },
  ): Promise<EarlierExercise[]>;
  /** When any exercise was last trained in those workouts; null before the first. */
  lastTrainedAt(
    trx: UserTransaction,
    before: { startedAt: string; workoutId: string },
  ): Promise<string | null>;
  /** The exercises the lifter has logged sets of. */
  trained(trx: UserTransaction): Promise<Set<string>>;
  /** When the lifter last started an exercise's progress anew, by exercise. */
  resets(trx: UserTransaction, exerciseIds: readonly string[]): Promise<Map<string, string>>;
  /** The documents of live programs, for the kinds of their weeks. */
  programs(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, unknown>>;
}

async function setsOf(trx: UserTransaction, rowIds: readonly string[]) {
  const sets = new Map<string, DoneSet[]>();
  if (rowIds.length === 0) return sets;
  const rows = await trx
    .selectFrom('logged_sets')
    .select(['workout_exercise_id', 'type', 'set_index', 'weight', 'weight_text', 'reps'])
    .select(['seconds', 'meters', 'rir', 'logged_at', 'modified_at'])
    .where('deleted_at', 'is', null)
    .where('workout_exercise_id', 'in', [...rowIds])
    .orderBy('set_index')
    .execute();
  for (const row of rows) {
    const { type, weight, reps, seconds, meters, rir } = row;
    const set = {
      ...{ type, weight, reps, seconds, meters, rir },
      index: row.set_index,
      weightText: row.weight_text,
      loggedAt: row.logged_at,
      modifiedAt: row.modified_at,
    };
    sets.set(row.workout_exercise_id, [...(sets.get(row.workout_exercise_id) ?? []), set]);
  }
  return sets;
}

async function earlier(
  trx: UserTransaction,
  exerciseIds: readonly string[],
  before: { startedAt: string; workoutId: string },
): Promise<EarlierExercise[]> {
  if (exerciseIds.length === 0) return [];
  const rows = await trx
    .selectFrom('workout_exercises as e')
    .innerJoin('workouts as w', (join) =>
      join.onRef('w.id', '=', 'e.workout_id').onRef('w.user_id', '=', 'e.user_id'),
    )
    .select(['e.id', 'e.exercise_id', 'e.slot_id'])
    .select(['e.workout_id', 'w.started_at', 'w.readiness'])
    .select(['w.program_id', 'w.cycle', 'w.week_number', 'w.day_id'])
    .where('e.deleted_at', 'is', null)
    .where('w.deleted_at', 'is', null)
    .where('e.exercise_id', 'in', [...exerciseIds])
    .where('w.started_at', '<', before.startedAt)
    .where('w.id', '!=', before.workoutId)
    .orderBy('w.started_at')
    .orderBy('e.position')
    .execute();
  const sets = await setsOf(
    trx,
    rows.map((row) => row.id),
  );
  return rows.flatMap((row) => {
    const own = sets.get(row.id);
    if (own === undefined) return [];
    const { program_id: programId, week_number: weekNumber } = row;
    return {
      exerciseId: row.exercise_id,
      slotId: row.slot_id,
      workoutId: row.workout_id,
      startedAt: row.started_at,
      week:
        programId === null || weekNumber === null
          ? null
          : { programId, weekNumber, cycle: row.cycle, dayId: row.day_id },
      madeLighter: isRecord(row.readiness) && row.readiness['level'] === 'lighter',
      sets: own,
    };
  });
}

/** A set kept only as passed over, with no weight and no reps, is no training. */
async function lastTrainedAt(
  trx: UserTransaction,
  before: { startedAt: string; workoutId: string },
): Promise<string | null> {
  const row = await trx
    .selectFrom('logged_sets as s')
    .innerJoin('workout_exercises as e', (join) =>
      join.onRef('e.id', '=', 's.workout_exercise_id').onRef('e.user_id', '=', 's.user_id'),
    )
    .innerJoin('workouts as w', (join) =>
      join.onRef('w.id', '=', 'e.workout_id').onRef('w.user_id', '=', 'e.user_id'),
    )
    .select('s.logged_at')
    .where('s.deleted_at', 'is', null)
    .where('e.deleted_at', 'is', null)
    .where('w.deleted_at', 'is', null)
    .where('w.started_at', '<', before.startedAt)
    .where('w.id', '!=', before.workoutId)
    .where((set) =>
      set.or([
        set('s.weight', '>', 0),
        set('s.reps', '>', 0),
        set('s.weight_text', 'is not', null),
      ]),
    )
    .orderBy('s.logged_at', 'desc')
    .limit(1)
    .executeTakeFirst();
  return row?.logged_at ?? null;
}

async function trained(trx: UserTransaction): Promise<Set<string>> {
  const rows = await trx
    .selectFrom('workout_exercises as e')
    .innerJoin('workouts as w', (join) =>
      join.onRef('w.id', '=', 'e.workout_id').onRef('w.user_id', '=', 'e.user_id'),
    )
    .innerJoin('logged_sets as s', (join) =>
      join.onRef('s.workout_exercise_id', '=', 'e.id').onRef('s.user_id', '=', 'e.user_id'),
    )
    .select('e.exercise_id')
    .distinct()
    .where('e.deleted_at', 'is', null)
    .where('w.deleted_at', 'is', null)
    .where('s.deleted_at', 'is', null)
    .execute();
  return new Set(rows.map((row) => row.exercise_id));
}

export function createLiveWorkoutRepository(): LiveWorkoutRepository {
  return {
    async latestOpen(trx, since) {
      const row = await trx
        .selectFrom('workouts')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('completed_at', 'is', null)
        .where('started_at', '>=', since)
        .orderBy('started_at', 'desc')
        .orderBy('id', 'desc')
        .executeTakeFirst();
      return row === undefined ? null : decodeRow('workouts', row);
    },
    async openOfDay(trx, day) {
      const row = await trx
        .selectFrom('workouts')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('completed_at', 'is', null)
        .where('program_id', '=', day.program_id)
        .where('cycle', '=', day.cycle)
        .where('week_number', '=', day.week_number)
        .where('day_id', '=', day.day_id)
        .orderBy('started_at', 'desc')
        .executeTakeFirst();
      return row === undefined ? null : decodeRow('workouts', row);
    },
    earlier,
    lastTrainedAt,
    trained,
    async resets(trx, exerciseIds) {
      if (exerciseIds.length === 0) return new Map();
      const rows = await trx
        .selectFrom('progress_resets')
        .select(['id', 'reset_at'])
        .where('deleted_at', 'is', null)
        .where('id', 'in', [...exerciseIds])
        .execute();
      return new Map(rows.map((row) => [row.id, row.reset_at]));
    },
    async programs(trx, ids) {
      if (ids.length === 0) return new Map();
      const rows = await trx
        .selectFrom('programs')
        .select(['id', 'document'])
        .where('deleted_at', 'is', null)
        .where('id', 'in', [...ids])
        .execute();
      return new Map(rows.map((row) => [row.id, row.document as unknown]));
    },
  };
}
