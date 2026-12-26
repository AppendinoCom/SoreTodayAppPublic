import { muscleMatches } from '../stats/muscles.js';
import { needsOf } from './equipment-needs.js';
import { COARSE_ITEMS, gymItemsOf } from './gym-items.js';
import { stapleScore } from './substitutes.js';
import type { RankedExercise } from './movement.js';

/**
 * Finding an exercise by what it trains and what it is done on, for a machine whose name nobody
 * knows.
 */

/** What an exercise is looked for by besides its name; what is left out rules nothing out. */
export interface ExerciseWish {
  /** A muscle of the vocabulary; a whole region stands for every muscle of it. */
  muscle?: string | undefined;
  /** An item of a gym (`leg-press`) or a word exercises list (`machine`). */
  equipment?: string | undefined;
}

/** What an exercise may list that is no equipment of a gym. */
const WITHOUT_ITEMS = ['bodyweight', 'other'];

/** Every machine there is: what an exercise needs that does not say which one it is done on. */
const ANY_MACHINE = [COARSE_ITEMS['machine'], COARSE_ITEMS['cardio-machine']];

/** Whether `id` is an item of a gym or a word exercises list. */
export const isEquipmentId = (id: string): boolean =>
  WITHOUT_ITEMS.includes(id) || Object.hasOwn(COARSE_ITEMS, id) || gymItemsOf([id]).size > 0;

/**
 * How closely an exercise belongs to the equipment: 1 when it lists it or can be done on nothing
 * else, more the more items would do as well, null when it is not done on it. One on a machine it
 * does not name is not taken for any of them: offered for a hip thrust machine, a machine deadlift
 * would pass for what the library has for it.
 */
export function equipmentCloseness(exercise: RankedExercise, id: string): number | null {
  if (exercise.equipment.includes(id)) return 1;
  const choices = needsOf(exercise).flatMap(({ anyOf }) =>
    anyOf.includes(id) && !ANY_MACHINE.includes(anyOf) ? [anyOf.length] : [],
  );
  return choices.length === 0 ? null : Math.min(...choices);
}

/** Whether it trains the muscle first and foremost and is done on the equipment. */
export const fitsWish = (exercise: RankedExercise, { muscle, equipment }: ExerciseWish): boolean =>
  (muscle === undefined || exercise.primary_muscles.some((each) => muscleMatches(muscle, each))) &&
  (equipment === undefined || equipmentCloseness(exercise, equipment) !== null);

/** The ones that fit, those made for the equipment first, then the plainer exercise. */
export function rankByWish<T extends RankedExercise>(
  exercises: readonly T[],
  wish: ExerciseWish,
): T[] {
  const closeness = (exercise: T) =>
    wish.equipment === undefined ? 1 : (equipmentCloseness(exercise, wish.equipment) ?? Infinity);
  return exercises
    .filter((exercise) => fitsWish(exercise, wish))
    .map((exercise) => ({ exercise, near: closeness(exercise), staple: stapleScore(exercise) }))
    .sort(
      (a, b) =>
        a.near - b.near || b.staple - a.staple || a.exercise.name.localeCompare(b.exercise.name),
    )
    .map(({ exercise }) => exercise);
}
