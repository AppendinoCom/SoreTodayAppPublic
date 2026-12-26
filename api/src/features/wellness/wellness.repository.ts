import type { UserTransaction } from '../../db/user-scope.js';
import {
  dayOfReadinessPlanKey,
  readinessPlanKey,
  readinessPlanOf,
} from '../../engine/wellness/readiness-plan.js';
import type { DayDocument, DayPlan } from '../../engine/wellness/wellness-days.js';
import type { CardioMetrics } from '../../engine/cardio/metrics.js';
import type { LoadEntry, LoadSet } from '../../engine/wellness/load-points.js';
import { SLEEP_GOAL } from '../../engine/wellness/tonight.js';
import { decodeRow } from '../../model/decode.js';

export interface WellnessRepository {
  /** Live wellness days from `from` to `to` (both counted). */
  days(trx: UserTransaction, from: string, to: string): Promise<DayDocument[]>;
  /** Live check-ins from `from` to `to` (both counted). */
  checkIns(trx: UserTransaction, from: string, to: string): Promise<DayDocument[]>;
  /**
   * The Readiness answers (`readinessPlan.<day>` settings rows) from `from` to `to`; a malformed
   * row is left out. The row's band and score stay here: only choice, level and auto leave.
   */
  plans(trx: UserTransaction, from: string, to: string): Promise<DayPlan[]>;
  /** What was done in the workouts started in `[from, to)`, moments. */
  done(trx: UserTransaction, from: string, to: string): Promise<LoadEntry[]>;
  /** The lifter's sleep goal as it was set; undefined when it never was. */
  sleepGoal(trx: UserTransaction): Promise<unknown>;
}

async function setsByExercise(trx: UserTransaction, ids: readonly string[]) {
  const sets = new Map<string, LoadSet[]>();
  if (ids.length === 0) return sets;
  const rows = await trx
    .selectFrom('logged_sets')
    .select(['workout_exercise_id', 'type', 'reps', 'weight', 'weight_text'])
    .select(['seconds', 'meters', 'rir', 'cardio'])
    .where('deleted_at', 'is', null)
    .where('workout_exercise_id', 'in', [...ids])
    .execute();
  for (const { workout_exercise_id: id, weight_text: weightText, cardio, ...set } of rows)
    sets.set(id, [
      ...(sets.get(id) ?? []),
      { ...set, weightText, cardio: cardio as CardioMetrics | null },
    ]);
  return sets;
}

async function done(trx: UserTransaction, from: string, to: string): Promise<LoadEntry[]> {
  const exercises = await trx
    .selectFrom('workout_exercises as we')
    .innerJoin('workouts as w', (join) =>
      join.onRef('w.user_id', '=', 'we.user_id').onRef('w.id', '=', 'we.workout_id'),
    )
    .select(['we.id', 'we.exercise_id', 'we.slot_id', 'w.plan'])
    .where('we.deleted_at', 'is', null)
    .where('w.deleted_at', 'is', null)
    .where('w.started_at', '>=', from)
    .where('w.started_at', '<', to)
    .execute();
  const sets = await setsByExercise(
    trx,
    exercises.map((exercise) => exercise.id),
  );
  return exercises.map(({ id, exercise_id: exerciseId, slot_id: slotId, plan }) => ({
    ...{ exerciseId, slotId, plan },
    sets: sets.get(id) ?? [],
  }));
}

export function createWellnessRepository(): WellnessRepository {
  return {
    done,
    async sleepGoal(trx) {
      const row = await trx
        .selectFrom('settings')
        .select('value')
        .where('id', '=', SLEEP_GOAL)
        .where('deleted_at', 'is', null)
        .executeTakeFirst();
      return row?.value;
    },
    async days(trx, from, to) {
      const rows = await trx
        .selectFrom('wellness_days')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('id', '>=', from)
        .where('id', '<=', to)
        .execute();
      return rows.map((record) => {
        const row = decodeRow('wellness_days', record);
        return { day: row.data.day, document: row.data.document, updatedAt: row.updatedAt };
      });
    },
    async checkIns(trx, from, to) {
      const rows = await trx
        .selectFrom('wellness_check_ins')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('id', '>=', from)
        .where('id', '<=', to)
        .execute();
      return rows.map((record) => {
        const row = decodeRow('wellness_check_ins', record);
        return { day: row.data.day, document: row.data.document, updatedAt: row.updatedAt };
      });
    },
    async plans(trx, from, to) {
      const rows = await trx
        .selectFrom('settings')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('id', '>=', readinessPlanKey(from))
        .where('id', '<=', readinessPlanKey(to))
        .execute();
      return rows.flatMap((record) => {
        const row = decodeRow('settings', record);
        const day = dayOfReadinessPlanKey(row.id);
        const plan = readinessPlanOf(row.data.value);
        return day === null || plan === null ? [] : [{ day, plan, updatedAt: row.updatedAt }];
      });
    },
  };
}
