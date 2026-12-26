import { deletedRow } from '../../../db/row-writer.js';
import { addedSetCount, addedSlot } from '../../../engine/workout/free-plan.js';
import { withSlotOrder } from '../../../engine/workout/sheet-order.js';
import { isComplete, slotIdOf } from '../../../engine/workout/sheet-types.js';
import type { RowDataOf } from '../../../model/rows.js';
import { ApiError } from '../../../plugins/api-error.js';
import {
  ownPlan,
  planWith,
  requireSheet,
  type ChangeContext,
  type ExercisePlace,
} from './change-context.js';

/** Changing what a workout consists of while training it, as the app does it. */

export async function skipExercise(
  context: ChangeContext,
  place: ExercisePlace,
  skipped: boolean,
): Promise<void> {
  requireSheet(context, place);
  if (!skipped && context.row(place) === undefined) return;
  await context.write(context.exerciseWith(place, { skipped }).rows);
}

/** Completes an exercise with sets left undone, or opens it again. */
export async function completeExercise(
  context: ChangeContext,
  place: ExercisePlace,
  completed: boolean,
): Promise<void> {
  const sheet = requireSheet(context, place);
  if (completed && (isComplete(sheet) || sheet.completedAt !== null)) return;
  if (!completed && context.row(place) === undefined) return;
  const change = { completed_at: completed ? context.at : null };
  await context.write(context.exerciseWith(place, change).rows);
}

/**
 * Puts an exercise at the end of the workout with a few working sets to fill in: as many as were
 * done of it last time. A free workout takes it into its plan; in a workout of a program it stands
 * outside the plan of the day.
 */
export async function addExercise(
  context: ChangeContext,
  { exercise_id, slot_id }: ExercisePlace,
): Promise<void> {
  const { deps, trx, workout } = context;
  const facts = (await deps.facts(trx, [exercise_id])).get(exercise_id);
  if (facts === undefined) throw new ApiError(404, 'no_such_exercise', 'No such exercise');
  const before = { startedAt: workout.data.started_at, workoutId: workout.id };
  const lastTime = (await deps.live.earlier(trx, [exercise_id], before)).at(-1);
  const count = addedSetCount(lastTime?.sets ?? [], facts.input_mode);
  if (!context.isFree) {
    const place = { exercise_id, slot_id: null };
    if (context.row(place) !== undefined) return;
    const extra_sets = { working: count };
    return context.write(context.exerciseWith(place, { extra_sets }).rows);
  }
  const { slots } = ownPlan(workout);
  const id = slot_id ?? deps.newId();
  if (slots.some((slot) => slotIdOf(slot) === id)) return;
  await context.write(
    planWith(context, [...slots, addedSlot(id, exercise_id, facts.input_mode, count)]),
  );
}

/** The rows of an exercise: for a slot all that was done for it, else the one added outside. */
const rowsOf = ({ tree }: ChangeContext, { exercise_id, slot_id }: ExercisePlace) =>
  tree.exercises.filter(({ exercise: { data } }) =>
    slot_id === null
      ? data.slot_id === null && data.exercise_id === exercise_id
      : data.slot_id === slot_id,
  );

const deletedRows = (context: ChangeContext, place: ExercisePlace) =>
  rowsOf(context, place).map(({ exercise, sets }) =>
    deletedRow(
      'workout_exercises',
      exercise.id,
      context.moment(exercise.updatedAt, ...sets.map((set) => set.updatedAt)),
    ),
  );

/**
 * Takes an exercise out of the workout with whatever was logged of it. A free workout's plan loses
 * the slot; a program day keeps it and only this workout leaves it out.
 */
export async function removeExercise(context: ChangeContext, place: ExercisePlace): Promise<void> {
  const sheet = context.sheet(place);
  if (sheet === undefined) return;
  const rows = deletedRows(context, place);
  if (sheet.slot === null) return context.write(rows);
  const slotId = slotIdOf(sheet.slot);
  if (context.isFree) {
    const { slots } = ownPlan(context.workout);
    const left = slots.filter((slot) => slotIdOf(slot) !== slotId);
    return context.write([...rows, ...planWith(context, left)]);
  }
  const patches = context.workout.data.slot_patches ?? {};
  const slot_patches = {
    ...patches,
    [slotId]: { ...patches[slotId], removed: true },
  } as RowDataOf<'workouts'>['slot_patches'];
  await context.write([...rows, ...context.workoutWith({ slot_patches })]);
}

/**
 * Forgets what was logged of an exercise in this workout. One the lifter added or swapped in
 * stays, with its sets empty again.
 */
export async function resetExercise(context: ChangeContext, place: ExercisePlace): Promise<void> {
  const sheet = requireSheet(context, place);
  const row = context.row(place);
  if (row === undefined) return;
  const isAdded = sheet.slotId === null && Object.keys(sheet.extraSets).length > 0;
  const sets = row.sets.map((set) =>
    deletedRow('logged_sets', set.id, context.moment(set.updatedAt)),
  );
  if (!sheet.swapped && !isAdded) {
    const { id, updatedAt } = row.exercise;
    const moment = context.moment(updatedAt, ...row.sets.map((set) => set.updatedAt));
    return context.write([deletedRow('workout_exercises', id, moment)]);
  }
  const extra_sets = isAdded ? row.exercise.data.extra_sets : null;
  const cleared = { skipped: false, extra_sets, removed_sets: null, completed_at: null };
  await context.write([...sets, ...context.exerciseWith(place, cleared).rows]);
}

/** Starts the workout over: nothing of it logged, skipped or swapped (the app's `reset`). */
export async function resetWorkout(context: ChangeContext): Promise<void> {
  await context.write(
    context.tree.exercises.map(({ exercise, sets }) => {
      const moment = context.moment(exercise.updatedAt, ...sets.map((set) => set.updatedAt));
      return deletedRow('workout_exercises', exercise.id, moment);
    }),
  );
}

/** Puts the exercises in the order of `places`: slot ids, `/exerciseId` outside the plan. */
export async function orderExercises(
  context: ChangeContext,
  places: readonly string[],
): Promise<void> {
  const rows = context.isFree
    ? planWith(context, withSlotOrder(ownPlan(context.workout).slots, places))
    : context.workoutWith({ exercise_order: [...places] });
  await context.write(rows);
}
