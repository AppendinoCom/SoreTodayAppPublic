import type { UserTransaction } from '../../db/user-scope.js';
import type { CardioLogEntry } from '../../engine/cardio/log.js';
import type { CardioMetrics } from '../../engine/cardio/metrics.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export interface CardioRepository {
  /** Live settings by key; a key never set is left out. */
  settings(trx: UserTransaction, keys: readonly string[]): Promise<DecodedRow<'settings'>[]>;
  /** Everything logged that has a time or a distance, oldest first. */
  log(trx: UserTransaction): Promise<CardioLogEntry[]>;
  /** The live sets of a workout exercise in the order they are done; null without the exercise. */
  setsOf(trx: UserTransaction, workoutExerciseId: string): Promise<LoggedSetRow[] | null>;
}

export type LoggedSetRow = DecodedRow<'logged_sets'>;

async function loggedSets(trx: UserTransaction, exerciseIds: readonly string[]) {
  const sets = new Map<string, CardioLogEntry['sets'][number][]>();
  if (exerciseIds.length === 0) return sets;
  const rows = await trx
    .selectFrom('logged_sets')
    .select(['workout_exercise_id', 'seconds', 'meters', 'cardio'])
    .where('deleted_at', 'is', null)
    .where('workout_exercise_id', 'in', [...exerciseIds])
    .orderBy((eb) => eb.case().when('type', '=', 'warmup').then(0).else(1).end())
    .orderBy('set_index')
    .execute();
  for (const { workout_exercise_id: id, seconds, meters, cardio } of rows) {
    const own = sets.get(id) ?? [];
    own.push({ seconds, meters, cardio: cardio as CardioMetrics | null });
    sets.set(id, own);
  }
  return sets;
}

async function log(trx: UserTransaction): Promise<CardioLogEntry[]> {
  const exercises = await trx
    .selectFrom('workout_exercises as we')
    .innerJoin('workouts as w', (join) =>
      join.onRef('w.user_id', '=', 'we.user_id').onRef('w.id', '=', 'we.workout_id'),
    )
    .select(['we.id', 'we.workout_id', 'we.exercise_id', 'we.slot_id', 'w.started_at', 'w.plan'])
    .where('we.deleted_at', 'is', null)
    .where('w.deleted_at', 'is', null)
    .where((eb) =>
      eb.exists(
        eb
          .selectFrom('logged_sets as s')
          .select('s.id')
          .whereRef('s.user_id', '=', 'we.user_id')
          .whereRef('s.workout_exercise_id', '=', 'we.id')
          .where('s.deleted_at', 'is', null)
          .where((set) => set.or([set('s.seconds', '>', 0), set('s.meters', 'is not', null)])),
      ),
    )
    .orderBy('w.started_at')
    .orderBy('we.position')
    .execute();
  const sets = await loggedSets(
    trx,
    exercises.map((exercise) => exercise.id),
  );
  return exercises.map((exercise) => ({
    workoutId: exercise.workout_id,
    startedAt: exercise.started_at,
    exerciseId: exercise.exercise_id,
    slotId: exercise.slot_id,
    plan: exercise.plan,
    sets: sets.get(exercise.id) ?? [],
  }));
}

export function createCardioRepository(): CardioRepository {
  return {
    log,
    async settings(trx, keys) {
      const rows = await trx
        .selectFrom('settings')
        .selectAll()
        .where('id', 'in', [...keys])
        .where('deleted_at', 'is', null)
        .execute();
      return rows.map((row) => decodeRow('settings', row));
    },
    async setsOf(trx, workoutExerciseId) {
      const exercise = await trx
        .selectFrom('workout_exercises')
        .select('id')
        .where('id', '=', workoutExerciseId)
        .where('deleted_at', 'is', null)
        .executeTakeFirst();
      if (exercise === undefined) return null;
      const rows = await trx
        .selectFrom('logged_sets')
        .selectAll()
        .where('workout_exercise_id', '=', workoutExerciseId)
        .where('deleted_at', 'is', null)
        .orderBy((eb) => eb.case().when('type', '=', 'warmup').then(0).else(1).end())
        .orderBy('set_index')
        .execute();
      return rows.map((row) => decodeRow('logged_sets', row));
    },
  };
}
