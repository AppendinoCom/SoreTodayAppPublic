import { hasKettlebellsFor } from '../gyms/kettlebell-pairs.js';
import { gymFitOf } from '../library/equipment-needs.js';
import { gymItemsOf } from '../library/gym-items.js';
import { rankSubstitutes } from '../library/substitutes.js';
import type { GymHere } from '../loads/gym-loads.js';
import type { JsonRecord } from '../plan/program-day.js';
import type { LiftCatalogue, LiftExercise } from './lift-exercise.js';
import { ofExercise } from './slots.js';

/**
 * A program day made fit for a gym (the app's `adapted_day.dart`): the same slots, sets and order,
 * the exercises the gym cannot do swapped for ones it can.
 */
export interface DaySwap {
  slotId: string;
  original: LiftExercise;
  /** Null when nothing the gym allows trains the same muscle: the slot stays as planned. */
  replacement: LiftExercise | null;
}

export interface AdaptedDay {
  slots: JsonRecord[];
  swaps: DaySwap[];
}

export interface AdaptInput {
  exercises: LiftCatalogue;
  gym: GymHere;
  trained: ReadonlySet<string>;
  /** Never chosen: what the lifter marked so. */
  excluded: ReadonlySet<string>;
}

const idsOf = (value: unknown): string[] | null =>
  Array.isArray(value) ? value.filter((id) => typeof id === 'string') : null;

/** The first of the plan's own alternatives, else the exercise's, that the gym allows. */
function ownStandIn(
  slot: JsonRecord,
  original: LiftExercise,
  { exercises, gym }: AdaptInput,
  taken: ReadonlySet<string>,
): LiftExercise | null {
  const items = gymItemsOf(gym.equipment);
  const candidates = (idsOf(slot['subs']) ?? original.substitution_ids)
    .filter((id) => !taken.has(id))
    .flatMap((id) => exercises.get(id) ?? []);
  const isDoable = (exercise: LiftExercise) =>
    !exercise.is_archived &&
    gymFitOf(exercise, items) === 'possible' &&
    hasKettlebellsFor(exercise, gym.weights);
  return candidates.find(isDoable) ?? null;
}

/** The slot keeps its id and its sets, so the volume is the plan's; nothing is chosen twice. */
export function adaptedDay(slots: readonly JsonRecord[], input: AdaptInput): AdaptedDay {
  const { exercises, gym, trained, excluded } = input;
  const items = gymItemsOf(gym.equipment);
  const inDay = new Set(slots.map((slot) => String(slot['exercise'] ?? '')));
  const swaps: DaySwap[] = [];
  const adapted = slots.map((slot) => {
    const original = exercises.get(String(slot['exercise'] ?? ''));
    if (original === undefined || gymFitOf(original, items) !== 'missing') return slot;
    const except = new Set([...inDay, ...excluded]);
    const replacement =
      ownStandIn(slot, original, input, except) ??
      rankSubstitutes(original, [...exercises.values()], {
        ...{ gym: items, trained, except, limit: 1 },
      })[0] ??
      null;
    swaps.push({ slotId: String(slot['id']), original, replacement });
    if (replacement === null) return slot;
    inDay.add(replacement.id);
    return ofExercise(slot, replacement.id);
  });
  return { slots: adapted, swaps };
}
