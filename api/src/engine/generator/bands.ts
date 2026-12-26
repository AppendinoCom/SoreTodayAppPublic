import { bandRoleOf, type BandRole } from '../bands/band-role.js';
import {
  assistedVariantOf,
  needsAssistance,
  startingBand,
  type BandSession,
} from '../bands/band-start.js';
import type { ChoiceScale } from '../bands/choice-scale.js';
import { bandLadder } from '../bands/gym-bands.js';
import { gymFitOf } from '../library/equipment-needs.js';
import { gymItemsOf } from '../library/gym-items.js';
import type { GymHere } from '../loads/gym-loads.js';
import type { JsonRecord } from '../plan/program-day.js';
import type { LiftCatalogue, LiftExercise } from './lift-exercise.js';
import type { PastWorkout } from './past.js';
import { workingSetsOf } from './readiness.js';
import type { Slot } from './slots.js';

/**
 * Bands put into a Smart workout (the app's `withSmartBands`): an exercise the lifter cannot do
 * unassisted yet becomes its band-assisted variant, and a band picked per set gets the gym's
 * ladder with the band to start from.
 */

export interface BandInput {
  catalogue: LiftCatalogue;
  workouts: readonly PastWorkout[];
  gym: GymHere | null;
}

const sessionsIn = (workouts: readonly PastWorkout[]): BandSession[] =>
  workouts.flatMap(({ startedAt, exercises }) =>
    exercises.map(({ exerciseId, sets }) => ({ exerciseId, at: startedAt, sets })),
  );

/** The list of a slot whose band is picked per set, as the app stores the gym's bands. */
function storedLadder(role: BandRole, target: string | null): JsonRecord {
  const { values, laterIs } = bandLadder(role, null, []);
  return {
    ...{ source: 'gymBands', band: role, laterIs },
    ...(target !== null && { target }),
    values: values.map(({ label, color, aka }) => ({
      label,
      ...(color !== null && { color }),
      ...(aka.length > 0 && { aka }),
    })),
  };
}

export function withSmartBands(
  lifts: readonly { slot: Slot; exercise: LiftExercise }[],
  { catalogue, workouts, gym }: BandInput,
): { slot: Slot; exercise: LiftExercise }[] {
  const sessions = sessionsIn(workouts);
  const items = gym === null ? null : gymItemsOf(gym.equipment);
  const known = [...catalogue.values()].filter((each) => !each.is_archived);
  const doable = (exercise: LiftExercise): LiftExercise => {
    const variant = assistedVariantOf(exercise, known);
    const isNeeded =
      variant !== null &&
      gymFitOf(variant, items) !== 'missing' &&
      needsAssistance(exercise.id, variant.id, sessions);
    return isNeeded ? variant : exercise;
  };
  return lifts.map(({ slot, exercise: picked }) => {
    const exercise = doable(picked);
    const done = { ...slot, exercise: exercise.id };
    const role = bandRoleOf(exercise);
    if (role === null || role === 'addedToWeight') return { slot: done, exercise };
    const ladder: ChoiceScale = bandLadder(role, gym?.weights ?? null, []);
    const [first = null] = workingSetsOf(done);
    const target = startingBand(ladder, exercise.id, sessions, first);
    return { slot: { ...done, input: 'choice', choices: storedLadder(role, target) }, exercise };
  });
}
