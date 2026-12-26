import { plannedSetsOf } from '../plan/planned-sets.js';
import { isRecord } from '../plan/program-day.js';
import type { CardioMetrics } from './metrics.js';
import { targetOf, zoneOfEffort } from './segment.js';

/**
 * How hard a finished session was (the app's `cardio_intensity.dart`): whether it was hard, and
 * what one of its minutes weighs. The load of the muscles and of the day both weigh by it.
 */

/** From this zone on a session is hard. */
const HARD_ZONE = 4;
/** Hard when this share of the recorded time or more was in zones 4 and 5. */
const HARD_SHARE = 0.4;

export interface IntensityFacts {
  /** Seconds in heart-rate zones 1 to 5 a watch recorded. */
  zoneSeconds?: readonly number[] | null;
  /** The hardest effort the lifter logged, 1 to 10. */
  effort?: number | null;
  /** The efforts of the plan's parts. */
  plannedEfforts?: readonly number[];
}

/**
 * Whether a session was hard, by the first of these that says anything: the time in each zone,
 * the effort the lifter felt, the plan's parts (any of them in zone 4 or above).
 */
export function wasHard({ zoneSeconds, effort, plannedEfforts = [] }: IntensityFacts): boolean {
  const total = (zoneSeconds ?? []).reduce((sum, seconds) => sum + seconds, 0);
  if (zoneSeconds && total > 0) {
    const top = zoneSeconds.slice(HARD_ZONE - 1).reduce((sum, seconds) => sum + seconds, 0);
    return top >= total * HARD_SHARE;
  }
  if (effort !== null && effort !== undefined) return zoneOfEffort(effort) >= HARD_ZONE;
  return plannedEfforts.some((planned) => zoneOfEffort(planned) >= HARD_ZONE);
}

/** How much a minute in each heart-rate zone counts against one in zone 3. */
const ZONE_WEIGHTS = [0.4, 0.6, 1, 1.6, 2.2] as const;

export const weightOfZone = (zone: number): number =>
  ZONE_WEIGHTS[Math.min(5, Math.max(1, zone)) - 1] as number;

/** A planned or recorded stretch: its zone, 1 to 5, and its seconds. */
export interface ZonePart {
  zone: number;
  seconds: number;
}

/** The weights of the zones by the time in each; null without any time. */
export function weightByTime(parts: readonly ZonePart[]): number | null {
  const total = parts.reduce((sum, { seconds }) => sum + seconds, 0);
  if (total <= 0) return null;
  return parts.reduce((sum, { zone, seconds }) => sum + seconds * weightOfZone(zone), 0) / total;
}

/** The parts of the slot it was trained from, when the workout carries its own plan. */
function plannedParts(plan: unknown, slotId: string | null): ZonePart[] {
  const slots = isRecord(plan) && Array.isArray(plan['slots']) ? plan['slots'] : [];
  const slot = slots.filter(isRecord).find((candidate) => candidate['id'] === slotId);
  if (slot === undefined) return [];
  return plannedSetsOf(slot).flatMap((set) => {
    const { cardio, seconds } = set;
    if (!isRecord(cardio)) return [];
    const zone = zoneOfEffort(targetOf(cardio).effort);
    return [{ zone, seconds: typeof seconds === 'number' ? seconds : 0 }];
  });
}

/**
 * What a minute of a session without a recorded heart rate weighs, by the first of these that says
 * anything: the hardest effort the lifter logged, the plan's parts by their time (all alike when
 * none has one). Nothing known is zone 3.
 */
export function minuteWeight(
  sets: readonly { cardio: CardioMetrics | null }[],
  plan: unknown,
  slotId: string | null,
): number {
  const felt = sets.flatMap(({ cardio }) =>
    typeof cardio?.effort === 'number' ? [cardio.effort] : [],
  );
  if (felt.length > 0) return weightOfZone(zoneOfEffort(Math.max(...felt)));
  const parts = plannedParts(plan, slotId);
  const timed = parts.some((part) => part.seconds > 0);
  return weightByTime(timed ? parts : parts.map(({ zone }) => ({ zone, seconds: 1 }))) ?? 1;
}
