import type { UserTransaction } from '../../db/user-scope.js';
import type { CardioMetrics } from '../../engine/cardio/metrics.js';
import type { PastSet, PastWorkout } from '../../engine/generator/past.js';
import { isRecord } from '../../engine/plan/program-day.js';
import type { RunProgram, SkippedDay } from '../../engine/stats/program-weeks.js';
import { decodeRow } from '../../model/decode.js';

/** What the statistics over time read of the lifter's rows. */
export interface TrainingLogRepository {
  /** Every live workout with its exercises and sets, oldest first. */
  workouts(trx: UserTransaction): Promise<PastWorkout[]>;
  /** The live programs with the changes of their slots, by id. */
  programs(trx: UserTransaction): Promise<Map<string, RunProgram>>;
  /** The days of program runs the lifter skipped. */
  skippedDays(trx: UserTransaction): Promise<SkippedDay[]>;
  /** The goal and the level of the training profile; null where none was chosen. */
  profile(trx: UserTransaction): Promise<{ goal: string | null; level: string | null }>;
}

async function setsByExercise(trx: UserTransaction): Promise<Map<string, PastSet[]>> {
  const rows = await trx
    .selectFrom('logged_sets')
    .select([
      'workout_exercise_id',
      'type',
      'set_index',
      'weight',
      'weight_text',
      'reps',
      'seconds',
      'meters',
      'rir',
      'cardio',
      'logged_at',
      'modified_at',
    ])
    .where('deleted_at', 'is', null)
    .orderBy('set_index')
    .execute();
  const sets = new Map<string, PastSet[]>();
  for (const row of rows) {
    const set: PastSet = {
      type: row.type,
      index: row.set_index,
      weight: row.weight,
      weightText: row.weight_text,
      reps: row.reps,
      seconds: row.seconds,
      meters: row.meters,
      rir: row.rir,
      cardio: row.cardio as CardioMetrics | null,
      loggedAt: row.logged_at,
      modifiedAt: row.modified_at,
    };
    const own = sets.get(row.workout_exercise_id);
    if (own === undefined) sets.set(row.workout_exercise_id, [set]);
    else own.push(set);
  }
  return sets;
}

async function exercisesByWorkout(
  trx: UserTransaction,
): Promise<Map<string, PastWorkout['exercises']>> {
  const rows = await trx
    .selectFrom('workout_exercises')
    .select(['id', 'workout_id', 'exercise_id', 'slot_id'])
    .where('deleted_at', 'is', null)
    .orderBy('position')
    .execute();
  const sets = await setsByExercise(trx);
  const exercises = new Map<string, PastWorkout['exercises']>();
  for (const row of rows) {
    const exercise = {
      exerciseId: row.exercise_id,
      slotId: row.slot_id,
      sets: sets.get(row.id) ?? [],
    };
    const own = exercises.get(row.workout_id);
    if (own === undefined) exercises.set(row.workout_id, [exercise]);
    else own.push(exercise);
  }
  return exercises;
}

async function workouts(trx: UserTransaction): Promise<PastWorkout[]> {
  const rows = await trx
    .selectFrom('workouts')
    .select([
      'id',
      'started_at',
      'completed_at',
      'paused_seconds',
      'paused_at',
      'name',
      'plan',
      'program_id',
      'cycle',
      'week_number',
      'day_id',
      'readiness',
    ])
    .where('deleted_at', 'is', null)
    .orderBy('started_at')
    .execute();
  const exercises = await exercisesByWorkout(trx);
  return rows.map((row) => ({
    id: row.id,
    startedAt: row.started_at,
    completedAt: row.completed_at,
    pausedSeconds: row.paused_seconds,
    pausedAt: row.paused_at,
    name: row.name,
    plan: row.plan,
    madeLighter: isRecord(row.readiness) && row.readiness['level'] === 'lighter',
    position:
      row.program_id !== null &&
      row.cycle !== null &&
      row.week_number !== null &&
      row.day_id !== null
        ? {
            programId: row.program_id,
            cycle: row.cycle,
            weekNumber: row.week_number,
            dayId: row.day_id,
          }
        : null,
    exercises: exercises.get(row.id) ?? [],
  }));
}

async function programs(trx: UserTransaction): Promise<Map<string, RunProgram>> {
  const rows = await trx
    .selectFrom('programs')
    .select(['id', 'name', 'document'])
    .where('deleted_at', 'is', null)
    .execute();
  const found = new Map<string, RunProgram & { changes: RunProgram['changes'][number][] }>(
    rows.map(({ id, name, document }) => [id, { id, name, document, changes: [] }]),
  );
  const changes = await trx
    .selectFrom('slot_changes')
    .selectAll()
    .where('deleted_at', 'is', null)
    .execute();
  for (const { data } of changes.map((row) => decodeRow('slot_changes', row)))
    found.get(data.program_id)?.changes.push({
      slotId: data.slot_id,
      cycle: data.cycle,
      weekNumber: data.week_number,
      dayId: data.day_id,
      patch: data.patch,
      changedAt: data.changed_at,
    });
  return found;
}

export function createTrainingLogRepository(): TrainingLogRepository {
  return {
    workouts,
    programs,
    async skippedDays(trx) {
      const rows = await trx
        .selectFrom('program_runs')
        .selectAll()
        .where('deleted_at', 'is', null)
        .execute();
      return rows
        .map((row) => decodeRow('program_runs', row))
        .flatMap(({ id, data }) =>
          data.skipped_days.map((day) => ({
            programId: id,
            cycle: day.cycle,
            weekNumber: day.week_number,
            dayId: day.day_id,
          })),
        );
    },
    async profile(trx) {
      const row = await trx
        .selectFrom('settings')
        .select('value')
        .where('id', '=', 'trainingProfile')
        .where('deleted_at', 'is', null)
        .executeTakeFirst();
      const profile = row?.value;
      const known = typeof profile === 'object' && profile !== null && !Array.isArray(profile);
      const text = (key: 'goal' | 'level') =>
        known && typeof profile[key] === 'string' ? profile[key] : null;
      return { goal: text('goal'), level: text('level') };
    },
  };
}
