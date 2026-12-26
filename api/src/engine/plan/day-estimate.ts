import { segmentSeconds, type CardioTarget } from '../cardio/segment.js';
import { isCardioPart, plannedSetsOf, type PlannedSet } from './planned-sets.js';
import type { JsonRecord } from './program-day.js';

/**
 * How long a day takes, as the app reckons it (`app/lib/domain/plan/day_estimate.dart`), pinned by
 * the shared cases in `fixtures/day-estimate.json`: setting up each exercise, every set, its rest.
 */

/** Seconds a set takes to do and the rest after it, by kind, when the plan does not say. */
const USUAL: Readonly<Record<string, { work: number; rest: number }>> = {
  warmup: { work: 30, rest: 30 },
  working: { work: 45, rest: 120 },
  drop: { work: 30, rest: 10 },
  partial: { work: 20, rest: 0 },
  hold: { work: 30, rest: 0 },
  myoRep: { work: 20, rest: 15 },
  extension: { work: 30, rest: 15 },
};
const WORKING = { work: 45, rest: 120 };

/** Changing stations and setting up, per exercise. */
const SETUP_SECONDS = 60;

const numberOr = (value: unknown, other: number): number =>
  typeof value === 'number' ? value : other;

/**
 * Seconds a set takes to do. A part of a cardio session lasts as long as it says, or as its
 * distance takes at its pace.
 */
function workOf(set: PlannedSet, usual: number): number {
  const { seconds, meters, cardio, holdSeconds } = set;
  const lasts = segmentSeconds({
    ...(typeof seconds === 'number' && { seconds }),
    ...(typeof meters === 'number' && { meters }),
    cardio: isCardioPart(set) ? (cardio as CardioTarget) : { kind: 'work', effort: 5 },
  });
  if (isCardioPart(set)) return lasts;
  return numberOr(holdSeconds, typeof seconds === 'number' ? seconds : Math.max(usual, lasts));
}

/** The parts of a cardio session follow one another: a recovery is a part of its own. */
export const estimateSlotSeconds = (slot: JsonRecord): number =>
  plannedSetsOf(slot).reduce((sum, set) => {
    const usual = USUAL[set.type] ?? WORKING;
    return (
      sum + workOf(set, usual.work) + numberOr(set['rest'], isCardioPart(set) ? 0 : usual.rest)
    );
  }, SETUP_SECONDS);

/** Minutes a day takes, rounded to five and never under five; 0 for a rest day. */
export function estimateDayMinutes(slots: readonly JsonRecord[]): number {
  if (slots.length === 0) return 0;
  const seconds = slots.reduce((sum, slot) => sum + estimateSlotSeconds(slot), 0);
  return Math.max(5, Math.round(seconds / 60 / 5) * 5);
}
