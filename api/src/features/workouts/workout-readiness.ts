import { liveRow, writeMoment, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { isRecord, records, type JsonRecord } from '../../engine/plan/program-day.js';
import {
  easedPatches,
  easedSlots,
  type EasedWorkout,
} from '../../engine/wellness/readiness-apply.js';
import type { DecodedRow } from '../../model/decode.js';
import { ROW_DATA } from '../../model/rows.js';

export interface EaseDeps {
  /** What the day's Readiness changes in a workout starting then, told once; null for nothing. */
  easeStart(
    trx: UserTransaction,
    userId: string,
    workout: { id: string; startedAt: string; slots: readonly JsonRecord[] },
  ): Promise<EasedWorkout | null>;
}

interface EaseStartedDeps extends EaseDeps {
  writer: RowWriter;
  now: () => Date;
  newId: () => string;
  repository: {
    workout(trx: UserTransaction, id: string): Promise<DecodedRow<'workouts'> | null>;
    exercisesOf(trx: UserTransaction, id: string): Promise<DecodedRow<'workout_exercises'>[]>;
  };
  plannedSlots(trx: UserTransaction, workouts: DecodedRow<'workouts'>[]): Promise<JsonRecord[][]>;
}

/** The workout with its mark, and the eased sets in its own plan or over the program's day. */
function easedRow(row: DecodedRow<'workouts'>, eased: EasedWorkout) {
  const { data } = row;
  const { plan, slot_patches: patches } = data;
  const own = { ...data, readiness: eased.mark };
  if (Object.keys(eased.groups).length === 0) return ROW_DATA.workouts.parse(own);
  if (data.program_id === null && isRecord(plan)) {
    const slots = easedSlots(records(plan['slots']), eased);
    return ROW_DATA.workouts.parse({ ...own, plan: { ...plan, slots } });
  }
  const before = (patches ?? {}) as Record<string, JsonRecord>;
  return ROW_DATA.workouts.parse({ ...own, slot_patches: easedPatches(before, eased) });
}

/** The sets it takes out, on the exercises there are and on new ones; the lifter can add them. */
function removedRows(
  deps: EaseStartedDeps,
  workoutId: string,
  exercises: readonly DecodedRow<'workout_exercises'>[],
  { removals }: EasedWorkout,
) {
  const first = exercises.reduce((max, { data }) => Math.max(max, data.position + 1), 0);
  return removals.map(({ slot_id, exercise_id, removed }, index) => {
    const known = exercises.find(({ data }) => data.slot_id === slot_id);
    const sets = known?.data.removed_sets ?? {};
    // A set the week's plan left out already is the same last one: it goes once.
    const working = [...new Set([...(sets.working ?? []), ...removed])].sort((a, b) => a - b);
    const data = ROW_DATA.workout_exercises.parse({
      ...(known?.data ?? {
        ...{ workout_id: workoutId, position: first + index },
        ...{ exercise_id, slot_id },
      }),
      removed_sets: { ...sets, working },
    });
    const at = writeMoment(deps.now, ...(known === undefined ? [] : [known.updatedAt]));
    return liveRow('workout_exercises', known?.id ?? deps.newId(), at, data);
  });
}

/** Puts what the day's Readiness asks on a workout just started, as the app does on the phone. */
export async function easeStarted(
  deps: EaseStartedDeps,
  trx: UserTransaction,
  userId: string,
  workoutId: string,
): Promise<void> {
  const row = await deps.repository.workout(trx, workoutId);
  if (row === null) return;
  const slots = (await deps.plannedSlots(trx, [row])).flat();
  const workout = { id: workoutId, startedAt: row.data.started_at, slots };
  const eased = await deps.easeStart(trx, userId, workout);
  if (eased === null) return;
  const exercises = await deps.repository.exercisesOf(trx, workoutId);
  await writeThrough(deps.writer, trx, userId, [
    liveRow('workouts', workoutId, writeMoment(deps.now, row.updatedAt), easedRow(row, eased)),
    ...removedRows(deps, workoutId, exercises, eased),
  ]);
}
