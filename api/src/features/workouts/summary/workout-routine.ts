import { liveRow, writeMoment, writeThrough, type RowWriter } from '../../../db/row-writer.js';
import type { UserTransaction } from '../../../db/user-scope.js';
import { hasOtherShape, routineOfWorkout } from '../../../engine/workout/free-plan.js';
import type { DecodedRow } from '../../../model/decode.js';
import { ROW_DATA } from '../../../model/rows.js';
import { ApiError } from '../../../plugins/api-error.js';
import type { WorkoutTree } from '../workouts.repository.js';
import { doneIn } from './done-exercises.js';

/** A workout outside a program kept as a routine, or its routine brought up to it, as in the app. */

type StoredRoutine = DecodedRow<'routines'>;

export interface RoutineOfWorkoutDeps {
  writer: RowWriter;
  now: () => Date;
  newId: () => string;
  routine(trx: UserTransaction, id: string): Promise<StoredRoutine | null>;
  routines(trx: UserTransaction): Promise<StoredRoutine[]>;
}

const isFree = ({ workout }: WorkoutTree) => workout.data.program_id === null;

async function routineOf(deps: RoutineOfWorkoutDeps, trx: UserTransaction, tree: WorkoutTree) {
  const { routine_id } = tree.workout.data;
  return routine_id === null ? null : deps.routine(trx, routine_id);
}

const asRoutine = (tree: WorkoutTree, as: { id: string; name: string }, newId: () => string) =>
  routineOfWorkout(
    { plan: tree.workout.data.plan, isFree: isFree(tree), exercises: doneIn(tree) },
    as,
    newId,
  );

/** What the workout can do for the lifter's routines (the app's `routineOffer`). */
export async function routineOfferOf(
  deps: RoutineOfWorkoutDeps,
  trx: UserTransaction,
  tree: WorkoutTree,
): Promise<'save' | 'update' | null> {
  if (!isFree(tree) || tree.workout.data.completed_at === null) return null;
  const done = asRoutine(tree, { id: '', name: '' }, deps.newId);
  if (done.slots.length === 0) return null;
  const stored = await routineOf(deps, trx, tree);
  if (stored === null) return 'save';
  return hasOtherShape(stored.data.document, done) ? 'update' : null;
}

/** Keeps the workout as a new routine; from then on it counts as one of that routine. */
export async function saveAsRoutine(
  deps: RoutineOfWorkoutDeps,
  { trx, userId, tree }: { trx: UserTransaction; userId: string; tree: WorkoutTree },
  name: string,
): Promise<string> {
  const { workout } = tree;
  const document = asRoutine(tree, { id: deps.newId(), name }, deps.newId);
  if (!isFree(tree) || document.slots.length === 0)
    throw new ApiError(409, 'nothing_to_keep', 'Only a workout of its own can become a routine');
  const at = writeMoment(deps.now, workout.updatedAt);
  const order = (await deps.routines(trx)).map(({ data }) => data.sort_order + 1);
  const routine = ROW_DATA.routines.parse({
    ...{ name: document.name, document, sort_order: Math.max(0, ...order) },
    ...{ created_at: at, edited_at: at, folder_id: null },
  });
  const trained = ROW_DATA.workouts.parse({
    ...workout.data,
    ...{ routine_id: document.id, name: document.name },
  });
  await writeThrough(deps.writer, trx, userId, [
    liveRow('routines', document.id, at, routine),
    liveRow('workouts', workout.id, at, trained),
  ]);
  return document.id;
}

/** Makes the routine the workout was trained from read as it was done. */
export async function updateRoutine(
  deps: RoutineOfWorkoutDeps,
  { trx, userId, tree }: { trx: UserTransaction; userId: string; tree: WorkoutTree },
): Promise<string> {
  const stored = isFree(tree) ? await routineOf(deps, trx, tree) : null;
  if (stored === null)
    throw new ApiError(409, 'no_routine', 'The workout was not trained from a routine');
  const document = asRoutine(tree, { id: stored.id, name: stored.data.name }, deps.newId);
  if (document.slots.length === 0)
    throw new ApiError(409, 'nothing_to_keep', 'The workout has no exercises');
  const at = writeMoment(deps.now, stored.updatedAt);
  const data = ROW_DATA.routines.parse({ ...stored.data, document, edited_at: at });
  await writeThrough(deps.writer, trx, userId, [liveRow('routines', stored.id, at, data)]);
  return stored.id;
}
