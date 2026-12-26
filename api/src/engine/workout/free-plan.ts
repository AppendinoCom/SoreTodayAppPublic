import type { JsonRecord } from '../plan/program-day.js';
import { isRecord } from '../plan/program-day.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import { withSets } from '../plan/slot-sets.js';
import { slotIdOf, type DoneExercise, type DoneSet } from './sheet-types.js';

/** The plan of a workout outside a program: an exercise added to it, and a workout done again. */

/**
 * How many working sets an exercise added during a workout starts with (the app's
 * `addedSetCount`): as many as last time, up to eight; three when it is new, one for a run.
 */
export function addedSetCount(lastTime: readonly DoneSet[], inputMode: string | null): number {
  const working = lastTime.filter((set) => set.type === 'working').length;
  if (working > 0) return Math.min(working, 8);
  return inputMode === 'distance' ? 1 : 3;
}

/** The slot of an exercise added during a workout: plain sets, no targets to guess. */
export function addedSlot(
  id: string,
  exerciseId: string,
  inputMode: string | null,
  setCount: number,
): JsonRecord {
  const input = inputMode === null || inputMode === 'numeric' ? {} : { input: inputMode };
  const sets = Array.from({ length: setCount }, () => ({ type: 'working' }));
  return withSets({ id, exercise: exerciseId, ...input }, sets);
}

const slotsOf = (plan: unknown): JsonRecord[] =>
  isRecord(plan) && Array.isArray(plan['slots']) ? plan['slots'].filter(isRecord) : [];

function inputOf(sets: readonly DoneSet[]): { input?: string } {
  if (sets.some((set) => set.meters !== null)) return { input: 'distance' };
  return sets.some((set) => set.weightText !== null) ? { input: 'text' } : {};
}

/** The slot with the exercise done in it; the note and the substitutions were the old one's. */
function asDone(slot: JsonRecord, exercises: readonly DoneExercise[]): JsonRecord {
  const done = exercises.filter((exercise) => exercise.slotId === slotIdOf(slot)).at(-1);
  if (done === undefined || done.exerciseId === slot['exercise']) return slot;
  const kept = Object.entries(slot).filter(([key]) => key !== 'note' && key !== 'subs');
  return { ...Object.fromEntries(kept), exercise: done.exerciseId };
}

/** A finished or running workout as its routine is made from it. */
export interface TrainedWorkout {
  /** The workout's own plan; null for a workout of a program. */
  plan: unknown;
  isFree: boolean;
  exercises: readonly DoneExercise[];
}

export type RoutineOfWorkout = JsonRecord & { id: string; name: string; slots: JsonRecord[] };

/**
 * The routine a workout amounts to (the app's `routineOfWorkout`): its plan with the exercises
 * really done in each slot, then whatever was trained outside the plan with as many sets as were
 * logged. A workout of a program carries no plan of its own, so all of it is outside.
 */
export function routineOfWorkout(
  { plan, isFree, exercises }: TrainedWorkout,
  { id, name }: { id: string; name: string },
  newId: () => string,
): RoutineOfWorkout {
  const own = isFree ? slotsOf(plan) : [];
  const slotIds = new Set(own.map(slotIdOf));
  const isOutside = (e: DoneExercise) => !isFree || e.slotId === null || !slotIds.has(e.slotId);
  const slots = [
    ...own.map((slot) => asDone(slot, exercises)),
    ...exercises
      .filter((exercise) => exercise.sets.length > 0 && isOutside(exercise))
      .map(({ exerciseId, sets }) =>
        withSets(
          { id: newId(), exercise: exerciseId, ...inputOf(sets) },
          sets.map(({ type }) => ({ type })),
        ),
      ),
  ];
  const kept = isFree && isRecord(plan) ? plan : {};
  const carried = ['progression', 'effort', 'note'].filter((field) => kept[field] !== undefined);
  return {
    ...Object.fromEntries(carried.map((field) => [field, kept[field]])),
    id,
    name: name.trim(),
    slots,
  };
}

/** How many sets of each kind a slot plans: `drop 1, working 3`. */
function setCounts(slot: JsonRecord): string {
  const counts = new Map<string, number>();
  for (const { type } of plannedSetsOf(slot)) counts.set(type, (counts.get(type) ?? 0) + 1);
  return [...counts]
    .map(([type, count]) => `${type} ${count}`)
    .sort()
    .join(', ');
}

/**
 * Whether two routines differ in what a lifter would call their shape (the app's
 * `hasOtherShape`): which exercises, in which order, with how many sets of each kind.
 */
export function hasOtherShape(a: unknown, b: unknown): boolean {
  const [left, right] = [slotsOf(a), slotsOf(b)];
  const isOther = (slot: JsonRecord, other: JsonRecord | undefined) =>
    other === undefined ||
    slot['exercise'] !== other['exercise'] ||
    setCounts(slot) !== setCounts(other);
  return left.length !== right.length || left.some((slot, index) => isOther(slot, right[index]));
}

export interface RepeatedWorkout extends TrainedWorkout {
  /** The routine a free workout was trained from. */
  routineId: string | null;
}

/**
 * The plan to train a workout again by, as a free workout (the app's `repeatPlanOf`): the
 * exercises it holds sets for with as many sets of each kind. A workout of a program is repeated
 * without the plan of its day. No slots when nothing was logged.
 */
export function repeatPlanOf(
  { routineId, ...workout }: RepeatedWorkout,
  name: string,
  newId: () => string,
): RoutineOfWorkout {
  const id = (workout.isFree ? routineId : null) ?? newId();
  const routine = routineOfWorkout(workout, { id, name }, newId);
  const trained = new Set(
    workout.exercises.filter((e) => e.sets.length > 0).map((e) => e.exerciseId),
  );
  return {
    ...routine,
    slots: routine.slots.filter((slot) => trained.has(String(slot['exercise']))),
  };
}
