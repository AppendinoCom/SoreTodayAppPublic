import type { JsonRecord } from '../plan/program-day.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import { daysBetween } from '../stats/period.js';
import { muscleRegionOf } from '../stats/muscles.js';
import { partOf, type BodyPart } from './demand.js';
import { activityOf, type PlanItem } from './item.js';
import { isProtecting, taperShare } from './proposals.js';
import type { MusclesOf } from './strength-load.js';

/**
 * How a program day is made lighter once the lifter accepted it (the app's `lighter_day.dart`):
 * one working set fewer on the lifts of `part` before a key activity, or `share` of the working
 * sets on every lift before a race. Weights and reps stay as the program has them.
 */
export type Lighter = { part: BodyPart } | { share: number };

/** What an accepted proposal of `activity` about `day` makes lighter; null when nothing any more. */
export function lighterFor(activity: PlanItem, day: string): Lighter | null {
  const part = partOf(activity);
  if (part !== null && isProtecting(activity, day)) return { part };
  if (activityOf(activity)?.importance !== 'race') return null;
  const share = taperShare(daysBetween(day, activity.day));
  return share < 1 ? { share } : null;
}

/** Whether the exercise works the part first of all. */
const works = (muscles: readonly string[], part: BodyPart): boolean =>
  muscles.some((muscle) => {
    const region = muscleRegionOf(muscle);
    return part === 'legs' ? region === 'legs' : region === 'back' || region === 'shoulders';
  });

function keptOf(working: number, muscles: readonly string[], lighter: Lighter): number {
  if ('part' in lighter) return works(muscles, lighter.part) ? working - 1 : working;
  return Math.max(1, Math.round(working * lighter.share));
}

/** The working sets taken out of one slot of a day. */
export interface SlotRemoval {
  slot_id: string;
  exercise_id: string;
  /** Their places among the slot's working sets, the last ones. */
  removed: number[];
}

/** The working sets to take out of each slot of a day; a lift keeps one at least. */
export function lighterRemovals(
  slots: readonly JsonRecord[],
  musclesOf: MusclesOf,
  lighter: Lighter,
): SlotRemoval[] {
  return slots.flatMap((slot) => {
    const working = plannedSetsOf(slot).filter(({ type }) => type === 'working').length;
    const exercise_id = String(slot['exercise'] ?? '');
    const keep = working <= 1 ? working : keptOf(working, musclesOf(exercise_id), lighter);
    const removed = Array.from({ length: working - keep }, (_, index) => keep + index);
    return removed.length === 0 ? [] : [{ slot_id: String(slot['id']), exercise_id, removed }];
  });
}
