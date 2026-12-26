import type { UserTransaction } from '../../db/user-scope.js';
import { TIP_SETTINGS } from '../../engine/tips/tip-settings.js';
import type { EarlierSession } from '../../engine/workout/previous-values.js';
import type { DoneSet } from '../../engine/workout/sheet-types.js';

/** What the lifter's one-rep maxes and loadable weights are told from. */
export interface PercentLoadsRepository {
  /** The finished trainings of these exercises, by exercise. */
  sessions(
    trx: UserTransaction,
    exerciseIds: readonly string[],
  ): Promise<Map<string, EarlierSession[]>>;
  /** When the lifter last started an exercise's progress anew, by exercise. */
  resets(trx: UserTransaction, exerciseIds: readonly string[]): Promise<Map<string, string>>;
  /** The settings that decide which weights can be loaded, by key. */
  settings(trx: UserTransaction): Promise<Map<string, unknown>>;
}

async function sessions(trx: UserTransaction, exerciseIds: readonly string[]) {
  const rows = await trx
    .selectFrom('logged_sets as s')
    .innerJoin('workout_exercises as e', (join) =>
      join.onRef('e.id', '=', 's.workout_exercise_id').onRef('e.user_id', '=', 's.user_id'),
    )
    .innerJoin('workouts as w', (join) =>
      join.onRef('w.id', '=', 'e.workout_id').onRef('w.user_id', '=', 'e.user_id'),
    )
    .select(['e.id', 'e.exercise_id', 'w.started_at'])
    .select(['s.type', 's.set_index', 's.weight', 's.weight_text', 's.reps', 's.seconds'])
    .select(['s.meters', 's.rir', 's.logged_at', 's.modified_at'])
    .where('s.deleted_at', 'is', null)
    .where('e.deleted_at', 'is', null)
    .where('w.deleted_at', 'is', null)
    .where('w.completed_at', 'is not', null)
    .where('e.exercise_id', 'in', [...exerciseIds])
    .orderBy('w.started_at')
    .orderBy('s.set_index')
    .execute();
  const byRow = new Map<string, { exerciseId: string; at: string; sets: DoneSet[] }>();
  for (const row of rows) {
    const { type, weight, reps, seconds, meters, rir } = row;
    const own = byRow.get(row.id) ?? { exerciseId: row.exercise_id, at: row.started_at, sets: [] };
    own.sets.push({
      ...{ type, weight, reps, seconds, meters, rir },
      index: row.set_index,
      weightText: row.weight_text,
      loggedAt: row.logged_at,
      modifiedAt: row.modified_at,
    });
    byRow.set(row.id, own);
  }
  const found = new Map<string, EarlierSession[]>();
  for (const { exerciseId, at, sets } of byRow.values()) {
    const session = { at, slotId: null, weekKind: 'normal' as const, sets };
    found.set(exerciseId, [...(found.get(exerciseId) ?? []), session]);
  }
  return found;
}

export const createPercentLoadsRepository = (): PercentLoadsRepository => ({
  sessions,
  async resets(trx, exerciseIds) {
    const rows = await trx
      .selectFrom('progress_resets')
      .select(['id', 'reset_at'])
      .where('deleted_at', 'is', null)
      .where('id', 'in', [...exerciseIds])
      .execute();
    return new Map(rows.map((row) => [row.id, row.reset_at]));
  },
  async settings(trx) {
    const rows = await trx
      .selectFrom('settings')
      .select(['id', 'value'])
      .where('deleted_at', 'is', null)
      .where('id', 'in', [...TIP_SETTINGS])
      .execute();
    return new Map(rows.map((row) => [row.id, row.value as unknown]));
  },
});
