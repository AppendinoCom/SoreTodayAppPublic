import { bandRoleOf } from '../bands/band-role.js';
import type { ConditioningBlock } from './conditioning.js';
import type { LiftExercise } from './lift-exercise.js';
import { suggestLoad, type LoadInput, type LoadSuggestion } from './load-advice.js';
import { withOneMoreInReserve, workingSetsOf } from './readiness.js';
import {
  newSlot,
  smartSeconds,
  tidySupersets,
  withExercise,
  withoutFields,
  withWorkingCount,
  type Slot,
} from './slots.js';
import type { SmartLift, SmartWorkout } from './smart.js';

/** The lifter's changes to a proposed workout (the app's `smart_workout.dart`). */

/** The lifts in another order or number: a superset left without its partner comes apart. */
function withLifts(workout: SmartWorkout, lifts: readonly SmartLift[]): SmartWorkout {
  const slots = tidySupersets(lifts.map(({ slot }) => slot));
  return { ...workout, lifts: lifts.map((lift, index) => ({ ...lift, slot: slots[index]! })) };
}

const withLift = (workout: SmartWorkout, index: number, lift: SmartLift): SmartWorkout => ({
  ...workout,
  lifts: workout.lifts.map((each, at) => (at === index ? lift : each)),
});

export const placeOfSlot = ({ lifts }: SmartWorkout, slotId: string): number =>
  lifts.findIndex(({ slot }) => slot.id === slotId);

export const withoutLift = (workout: SmartWorkout, index: number): SmartWorkout =>
  withLifts(
    workout,
    workout.lifts.filter((_, at) => at !== index),
  );

/** The lift at `from` moved to the place it ends up at. */
export function movedLift(workout: SmartWorkout, from: number, to: number): SmartWorkout {
  const lifts = [...workout.lifts];
  const [lift] = lifts.splice(from, 1);
  if (lift === undefined) return workout;
  lifts.splice(to, 0, lift);
  return withLifts(workout, lifts);
}

/** The weight for an exercise the lifter chose; a band picked per set has none. */
function loadFor(
  input: LoadInput,
  { readiness }: SmartWorkout,
  exercise: LiftExercise,
  slot: Slot,
): LoadSuggestion | null {
  const role = bandRoleOf(exercise);
  if (role === 'assistance' || role === 'resistance') return null;
  const ease = readiness.adjustment.level;
  return suggestLoad(input, exercise, { working: workingSetsOf(slot), rule: 'double', ease });
}

/** Another exercise in place of one, with as many working sets; what was lighter stays lighter. */
export function replacedLift(
  workout: SmartWorkout,
  index: number,
  exercise: LiftExercise,
  input: LoadInput,
): SmartWorkout {
  const lift = workout.lifts[index];
  if (lift === undefined) return workout;
  // How the old exercise picks its load says nothing about the new one.
  const kept = withoutFields(lift.slot, 'input', 'choices');
  const { prescription, withRir, readiness } = workout;
  const fresh = withExercise(kept, exercise, prescription, withRir);
  const slot = readiness.patched.includes(fresh.id) ? withOneMoreInReserve(fresh) : fresh;
  const load = loadFor(input, workout, exercise, slot);
  return withLift(workout, index, { ...lift, exercise, slot, load });
}

/** The lifter's count of working sets is theirs: nothing of a Readiness cut to put back. */
export function withSetCount(workout: SmartWorkout, index: number, count: number): SmartWorkout {
  const lift = workout.lifts[index];
  if (lift === undefined || count < 1) return workout;
  const uncut = new Map(workout.readiness.uncut);
  uncut.delete(lift.slot.id);
  const slot = withWorkingCount(lift.slot, count);
  return {
    ...withLift(workout, index, { ...lift, slot }),
    readiness: { ...workout.readiness, uncut },
  };
}

function freeSlotId({ lifts }: SmartWorkout): string {
  const taken = new Set(lifts.map(({ slot }) => slot.id));
  let number = lifts.length + 1;
  while (taken.has(`s${number}`)) number += 1;
  return `s${number}`;
}

/** An exercise added at the end with the goal's sets. */
export function withAddedLift(
  workout: SmartWorkout,
  exercise: LiftExercise,
  input: LoadInput,
): SmartWorkout {
  const { prescription, withRir } = workout;
  const slot = newSlot(freeSlotId(workout), exercise, prescription, {
    ...{ withRir, warmups: 0, working: prescription.defaultSets },
  });
  const [muscle = ''] = exercise.primary_muscles;
  const load = loadFor(input, workout, exercise, slot);
  return { ...workout, lifts: [...workout.lifts, { slot, exercise, muscle, load }] };
}

/** Another cardio block, or none; a block the lifter chose is theirs, not an eased one. */
export const withConditioning = (
  workout: SmartWorkout,
  conditioning: ConditioningBlock | null,
): SmartWorkout => ({
  ...{ ...workout, conditioning },
  readiness: { ...workout.readiness, blockBefore: null },
});

const secondsOf = (slots: readonly Slot[], block: ConditioningBlock | null): number =>
  smartSeconds(slots) + (block?.minutes ?? 0) * 60;

/** The time the session takes, in whole minutes. */
export const estimatedMinutes = ({ lifts, conditioning }: SmartWorkout): number =>
  Math.ceil(
    secondsOf(
      lifts.map(({ slot }) => slot),
      conditioning,
    ) / 60,
  );

/** The working sets Readiness took off a lift. */
export function setsCut({ readiness }: SmartWorkout, { slot }: SmartLift): number {
  const kept = workingSetsOf(slot).length;
  return Math.max(0, (readiness.uncut.get(slot.id) ?? kept) - kept);
}

/** About how long it would take without the Readiness cut and the easier cardio block. */
export function uncutMinutes(workout: SmartWorkout): number {
  const { lifts, readiness, conditioning } = workout;
  const slots = lifts.map((lift) => {
    const cut = setsCut(workout, lift);
    return cut === 0
      ? lift.slot
      : withWorkingCount(lift.slot, workingSetsOf(lift.slot).length + cut);
  });
  return Math.ceil(secondsOf(slots, readiness.blockBefore ?? conditioning) / 60);
}
