import type { UserTransaction } from '../../db/user-scope.js';
import type { RecordSession } from '../../engine/stats/records.js';

export interface WorkoutFacts {
  id: string;
  name: string | null;
  startedAt: string;
  completedAt: string | null;
  programId: string | null;
  dayId: string | null;
}

/** Reads of one client's rows, in a transaction scoped to the client (`act_as`). */
export interface CoachOverviewRepository {
  /** Live workouts started from `from` on, newest first, and the newest one before. */
  workoutsSince(trx: UserTransaction, from: string): Promise<WorkoutFacts[]>;
  /** The newest finished workout, whenever it was. */
  lastFinished(trx: UserTransaction): Promise<WorkoutFacts | null>;
  /** Every logged exercise of the given exercises, all time. */
  exerciseLog(trx: UserTransaction, exerciseIds: readonly string[]): Promise<RecordSession[]>;
  /** Exercise ids of the workouts. */
  exercisesOf(trx: UserTransaction, workoutIds: readonly string[]): Promise<string[]>;
  /** Names of the days of the given programs: `programId/dayId` → name. */
  dayNames(trx: UserTransaction, programIds: readonly string[]): Promise<Map<string, string>>;
}

const workoutColumns = [
  'id',
  'name',
  'started_at',
  'completed_at',
  'program_id',
  'day_id',
] as const;

const factsOf = (row: {
  id: string;
  name: string | null;
  started_at: string;
  completed_at: string | null;
  program_id: string | null;
  day_id: string | null;
}): WorkoutFacts => ({
  id: row.id,
  name: row.name,
  startedAt: row.started_at,
  completedAt: row.completed_at,
  programId: row.program_id,
  dayId: row.day_id,
});

/** `{days: [{id, name}]}` of a program document, read loosely. */
function daysOf(document: unknown): { id: string; name: string }[] {
  if (typeof document !== 'object' || document === null) return [];
  const days = (document as { days?: unknown }).days;
  if (!Array.isArray(days)) return [];
  return days.flatMap((day: unknown) => {
    const { id, name } = (day ?? {}) as { id?: unknown; name?: unknown };
    return typeof id === 'string' && typeof name === 'string' ? [{ id, name }] : [];
  });
}

async function exerciseLog(
  trx: UserTransaction,
  exerciseIds: readonly string[],
): Promise<RecordSession[]> {
  if (exerciseIds.length === 0) return [];
  const exercises = await trx
    .selectFrom('workout_exercises as we')
    .innerJoin('workouts as w', (join) =>
      join.onRef('w.user_id', '=', 'we.user_id').onRef('w.id', '=', 'we.workout_id'),
    )
    .select(['we.id as id', 'we.workout_id', 'we.exercise_id', 'w.started_at'])
    .where('we.deleted_at', 'is', null)
    .where('w.deleted_at', 'is', null)
    .where('we.exercise_id', 'in', [...exerciseIds])
    .orderBy('w.started_at')
    .orderBy('we.position')
    .execute();
  if (exercises.length === 0) return [];
  const sets = await trx
    .selectFrom('logged_sets')
    .select(['workout_exercise_id', 'type', 'weight', 'weight_text', 'reps', 'seconds', 'meters'])
    .where('deleted_at', 'is', null)
    .where(
      'workout_exercise_id',
      'in',
      exercises.map((e) => e.id),
    )
    .orderBy('set_index')
    .execute();
  return exercises.map((exercise) => ({
    workoutId: exercise.workout_id,
    startedAt: exercise.started_at,
    exerciseId: exercise.exercise_id,
    sets: sets
      .filter((set) => set.workout_exercise_id === exercise.id)
      .map((set) => ({
        type: set.type,
        weight: set.weight,
        weightText: set.weight_text,
        reps: set.reps,
        seconds: set.seconds,
        meters: set.meters,
      })),
  }));
}

async function dayNames(
  trx: UserTransaction,
  programIds: readonly string[],
): Promise<Map<string, string>> {
  if (programIds.length === 0) return new Map();
  const rows = await trx
    .selectFrom('programs')
    .select(['id', 'document'])
    .where('id', 'in', [...programIds])
    .execute();
  return new Map(
    rows.flatMap((row) => daysOf(row.document).map((day) => [`${row.id}/${day.id}`, day.name])),
  );
}

export function createCoachOverviewRepository(): CoachOverviewRepository {
  const live = (trx: UserTransaction) =>
    trx.selectFrom('workouts').select(workoutColumns).where('deleted_at', 'is', null);
  return {
    async workoutsSince(trx, from) {
      const rows = await live(trx)
        .where('started_at', '>=', from)
        .orderBy('started_at', 'desc')
        .execute();
      return rows.map(factsOf);
    },
    async lastFinished(trx) {
      const row = await live(trx)
        .where('completed_at', 'is not', null)
        .orderBy('started_at', 'desc')
        .limit(1)
        .executeTakeFirst();
      return row === undefined ? null : factsOf(row);
    },
    exerciseLog,
    async exercisesOf(trx, workoutIds) {
      if (workoutIds.length === 0) return [];
      const rows = await trx
        .selectFrom('workout_exercises')
        .select('exercise_id')
        .distinct()
        .where('deleted_at', 'is', null)
        .where('workout_id', 'in', [...workoutIds])
        .execute();
      return rows.map((row) => row.exercise_id);
    },
    dayNames,
  };
}

export { daysOf };
