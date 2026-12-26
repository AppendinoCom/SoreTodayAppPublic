import { instantNow, liveRow, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { JsonRecord } from '../../engine/plan/program-day.js';
import type { DecodedRow } from '../../model/decode.js';
import { ROW_DATA } from '../../model/rows.js';

/** The working sets of a slot the lifter agreed to leave out of the day. */
export interface LeftOutSets {
  slot_id: string;
  exercise_id: string;
  removed: number[];
}

export interface LighterDeps {
  /** What to leave out of a program day started then, told once; empty for a day as planned. */
  lighterDay(
    trx: UserTransaction,
    userId: string,
    workout: { startedAt: string; slots: readonly JsonRecord[] },
  ): Promise<LeftOutSets[]>;
}

interface LightenDeps extends LighterDeps {
  writer: RowWriter;
  now: () => Date;
  newId: () => string;
  repository: {
    workout(trx: UserTransaction, id: string): Promise<DecodedRow<'workouts'> | null>;
  };
  plannedSlots(trx: UserTransaction, workouts: DecodedRow<'workouts'>[]): Promise<JsonRecord[][]>;
}

/** Takes the agreed sets out of a program day just started; the lifter can add them back. */
export async function lightenDay(
  deps: LightenDeps,
  trx: UserTransaction,
  userId: string,
  workoutId: string,
): Promise<void> {
  const row = await deps.repository.workout(trx, workoutId);
  if (row === null) return;
  const slots = (await deps.plannedSlots(trx, [row])).flat();
  const day = { startedAt: row.data.started_at, slots };
  const leftOut = await deps.lighterDay(trx, userId, day);
  const at = instantNow(deps.now);
  const rows = leftOut.map(({ slot_id, exercise_id, removed }, position) => {
    const place = { workout_id: workoutId, position, exercise_id, slot_id };
    const data = { ...place, removed_sets: { working: removed } };
    return liveRow('workout_exercises', deps.newId(), at, ROW_DATA.workout_exercises.parse(data));
  });
  if (rows.length > 0) await writeThrough(deps.writer, trx, userId, rows);
}
