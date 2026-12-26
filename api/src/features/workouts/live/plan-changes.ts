import { deletedRow, liveRow } from '../../../db/row-writer.js';
import {
  activeSlotChanges,
  applySlotPatch,
  resolveRunDay,
  type JsonRecord,
} from '../../../engine/plan/program-day.js';
import {
  composeSlotPatches,
  lastingSlotPatch,
  mergeSlotPatches,
  slotEditPatch,
  swapExercisePatch,
} from '../../../engine/plan/slot-patch.js';
import { slotIdOf } from '../../../engine/workout/sheet-types.js';
import { setsDoneBeforeSwap } from '../../../engine/workout/swap-sets.js';
import { ROW_DATA, type RowDataOf } from '../../../model/rows.js';
import { ApiError } from '../../../plugins/api-error.js';
import {
  ownPlan,
  planWith,
  runDay,
  type ChangeContext,
  type ExercisePlace,
  type Rows,
} from './change-context.js';
import { lastingReachOf, routineSlotsOf } from './lasting.js';

/**
 * Changing how a workout is planned while training it: another exercise in a slot, other sets,
 * for today only or for good (the app's `swapExercise` and `WorkoutSlotEdits`). Sets already
 * logged stay as they were.
 */

/** The exercise in its slot of the plan; what is left of one swapped out has none. */
function plannedSheet(context: ChangeContext, { slot_id }: ExercisePlace) {
  const sheet = context.sheets.find(({ slot }) => slot !== null && slotIdOf(slot) === slot_id);
  if (sheet?.slot == null)
    throw new ApiError(404, 'exercise_not_in_workout', 'The workout has no such planned exercise');
  return { ...sheet, slot: sheet.slot };
}

const patchedSlots = (slots: readonly JsonRecord[], slotId: string, patch: JsonRecord) =>
  slots.map((slot) => (slotIdOf(slot) === slotId ? applySlotPatch(slot, patch) : slot));

const reachOf = async (context: ChangeContext, slot: JsonRecord, lasting: boolean) => {
  if (!lasting) return null;
  const { deps, trx, workout, isManaged } = context;
  return (await lastingReachOf(deps, trx, workout, isManaged))(slot);
};

/** The stored routine with the same change of the slot. */
async function routineRows(context: ChangeContext, slotId: string, patch: JsonRecord) {
  const { routine_id } = context.workout.data;
  const stored = routine_id === null ? null : await context.deps.routine(context.trx, routine_id);
  if (stored === null) return [];
  const document = stored.data.document as JsonRecord;
  const slots = patchedSlots(routineSlotsOf(document), slotId, patch);
  const edited_at = context.at > stored.data.edited_at ? context.at : stored.data.edited_at;
  const edited = { document: { ...document, slots }, edited_at };
  const data = ROW_DATA.routines.parse({ ...stored.data, ...edited });
  return [liveRow('routines', stored.id, context.moment(stored.updatedAt), data)];
}

/** A change of the program's slot in force from the day of the workout on; null is the plan again. */
function slotChangeRow(context: ChangeContext, slotId: string, patch: JsonRecord | null): Rows {
  const day = runDay(context);
  if (day === null) return [];
  const change = { ...day, slot_id: slotId, patch, changed_at: context.at };
  const data = ROW_DATA.slot_changes.parse(change);
  return [liveRow('slot_changes', context.deps.newId(), context.moment(), data)];
}

/** The sets of the slot `to` need not do: done before the swap, or taken out by the lifter. */
function removedBySwap({ tree }: ChangeContext, slot: JsonRecord, to: string) {
  const exercises = tree.exercises.map(({ exercise: { data }, sets }) => ({
    ...{ exerciseId: data.exercise_id, slotId: data.slot_id, removedSets: data.removed_sets },
    sets: sets.map((set) => ({ type: set.data.type, index: set.data.set_index })),
  }));
  const removed = setsDoneBeforeSwap(slot, exercises, to);
  return Object.keys(removed).length > 0 ? { removed_sets: removed } : {};
}

/**
 * Makes `to` the exercise done for a slot in this workout, for the sets still to do: the slot's
 * exercise is the one of its rows that comes last. Rows with nothing logged go; one with sets
 * stays as what was done before.
 */
function rowsOfSlot(
  context: ChangeContext,
  slot: JsonRecord,
  to: string,
  isPlanned: boolean,
): Rows {
  const { tree, moment } = context;
  const slotId = slotIdOf(slot);
  const ofSlot = tree.exercises.filter(({ exercise }) => exercise.data.slot_id === slotId);
  const isKept = ({ exercise, sets }: (typeof ofSlot)[number]) =>
    sets.length > 0 || exercise.data.exercise_id === to;
  const dropped = ofSlot
    .filter((row) => !isKept(row))
    .map(({ exercise }) =>
      deletedRow('workout_exercises', exercise.id, moment(exercise.updatedAt)),
    );
  const own = ofSlot.some(({ exercise }) => exercise.data.exercise_id === to);
  const change = removedBySwap(context, slot, to);
  if (!own && isPlanned && !ofSlot.some(isKept) && !('removed_sets' in change)) return dropped;
  const position = Math.max(-1, ...tree.exercises.map((row) => row.exercise.data.position)) + 1;
  const place = { exercise_id: to, slot_id: slotId };
  return [...dropped, ...context.exerciseWith(place, { position, ...change }).rows];
}

/** The exercise the program itself has in a slot; null outside a program. */
async function originalOf(context: ChangeContext, slotId: string): Promise<unknown> {
  const day = runDay(context);
  const run = day === null ? null : await context.deps.run(context.trx, day.program_id);
  if (day === null || run === null) return null;
  const at = { cycle: day.cycle, weekNumber: day.week_number, dayId: day.day_id };
  const slots = resolveRunDay(run.document, [], at)?.slots ?? [];
  return slots.find((slot) => slotIdOf(slot) === slotId)?.['exercise'] ?? null;
}

/**
 * Does another exercise in a slot: in this workout only, or for good; today for the sets not done
 * yet. A free workout has no program to go back to, so the exercise takes the slot of the plan it
 * carries.
 */
export async function swapExercise(
  context: ChangeContext,
  place: ExercisePlace,
  { to, lasting }: { to: string; lasting: boolean },
): Promise<void> {
  const { deps, trx, workout } = context;
  const { slot, exerciseId, swapped } = plannedSheet(context, place);
  if (exerciseId === to && !(lasting && swapped)) return;
  if (!(await deps.facts(trx, [to])).has(to))
    throw new ApiError(404, 'no_such_exercise', 'No such exercise');
  const slotId = slotIdOf(slot);
  const reach = await reachOf(context, slot, lasting);
  const patch = swapExercisePatch(to, slot);
  if (context.isFree) {
    return context.write([
      ...planWith(context, patchedSlots(ownPlan(workout).slots, slotId, patch)),
      ...rowsOfSlot(context, slot, to, true),
      ...(reach === 'routine' ? await routineRows(context, slotId, patch) : []),
    ]);
  }
  // Choosing the program's own exercise goes back to the plan.
  const isOriginal = (await originalOf(context, slotId)) === to;
  const lastingRows =
    reach === 'program' ? slotChangeRow(context, slotId, isOriginal ? null : patch) : [];
  const isPlanned = reach === 'program' || slot['exercise'] === to;
  await context.write([...lastingRows, ...rowsOfSlot(context, slot, to, isPlanned)]);
}

/** The lasting change of a program's slot, over an earlier one, and the slot as the run plans it. */
async function programChange(context: ChangeContext, before: JsonRecord, edited: JsonRecord) {
  const day = runDay(context);
  const run = day === null ? null : await context.deps.run(context.trx, day.program_id);
  if (day === null || run === null) return null;
  const slotId = slotIdOf(before);
  const at = { cycle: day.cycle, weekNumber: day.week_number, dayId: day.day_id };
  const earlier = activeSlotChanges(run.document, run.changes, at).get(slotId);
  const patch = composeSlotPatches(earlier?.patch, lastingSlotPatch(before, edited));
  const change = { ...at, slotId, patch, changedAt: context.at };
  const planned = resolveRunDay(run.document, [...run.changes, change], at)?.slots.find(
    (slot) => slotIdOf(slot) === slotId,
  );
  return { rows: slotChangeRow(context, slotId, patch), planned: planned ?? null };
}

/**
 * What this workout alone keeps of an edit. When the change also went into the program, only what
 * it needs on top of that, so the program's word stands wherever it already says the same.
 */
function todayRows(
  context: ChangeContext,
  { before, edited, planned }: { before: JsonRecord; edited: JsonRecord; planned?: JsonRecord },
): Rows {
  const slotId = slotIdOf(before);
  const patches = (context.workout.data.slot_patches ?? {}) as Record<string, JsonRecord>;
  const kept =
    planned === undefined
      ? mergeSlotPatches(patches[slotId], slotEditPatch(before, edited))
      : slotEditPatch(planned, edited);
  const others = Object.entries(patches).filter(([id]) => id !== slotId);
  const own = Object.keys(kept).length > 0 ? [[slotId, kept] as const] : [];
  const all = Object.fromEntries([...others, ...own]);
  const slot_patches = Object.keys(all).length > 0 ? all : null;
  return context.workoutWith({ slot_patches } as Partial<RowDataOf<'workouts'>>);
}

/** Plans an exercise of the workout as `edited`: its sets, their kinds, effort and rest. */
export async function editSlot(
  context: ChangeContext,
  place: ExercisePlace,
  { slot: given, lasting }: { slot: JsonRecord; lasting: boolean },
): Promise<void> {
  const { slot: before } = plannedSheet(context, place);
  // What is done in the slot changes by a swap, never by the way its sets are planned.
  const edited: JsonRecord = { ...given, id: before['id'], exercise: before['exercise'] };
  const patch = slotEditPatch(before, edited);
  if (Object.keys(patch).length === 0) return;
  const slotId = slotIdOf(before);
  const reach = await reachOf(context, before, lasting);
  if (context.isFree) {
    const slots = patchedSlots(ownPlan(context.workout).slots, slotId, patch);
    const routine = reach === 'routine' ? await routineRows(context, slotId, patch) : [];
    return context.write([...planWith(context, slots), ...routine]);
  }
  const lastingChange = reach === 'program' ? await programChange(context, before, edited) : null;
  const planned = lastingChange?.planned ?? undefined;
  await context.write([
    ...(lastingChange?.rows ?? []),
    ...todayRows(context, { before, edited, ...(planned !== undefined && { planned }) }),
  ]);
}
