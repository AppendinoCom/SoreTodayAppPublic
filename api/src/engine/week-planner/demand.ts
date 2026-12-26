import { weightOfZone } from '../cardio/intensity.js';
import { plannedMinutes } from '../cardio/planned.js';
import { isHardType, type SessionType } from '../cardio/template.js';
import { doseLoad, MAX_SETS, type CardioLoad } from '../stats/cardio-load.js';
import { muscleRegionOf, type Region } from '../stats/muscles.js';
import {
  activityOf,
  cardioOf,
  isLegHeavy,
  minutesOf,
  ZONE_OF_EFFORT,
  type Effort,
  type OwnActivity,
  type PlanItem,
} from './item.js';
import type { StrengthLoad } from './strength-load.js';

/**
 * What a planned item asks of the legs, the upper body (back and shoulders) and the whole system,
 * each from 0 to 1 (the app's `activity_demand.dart`).
 */
export interface Demand {
  legs: number;
  upper: number;
  systemic: number;
}

const NOTHING: Demand = { legs: 0, upper: 0, systemic: 0 };

/** From this much leg demand on an activity counts as hard on the legs. */
export const HARD_ON_LEGS = 4 / MAX_SETS;

const EFFORT_BASE: Readonly<Record<Effort, number>> = { easy: 0.3, moderate: 0.6, hard: 0.9 };

const capped = (value: number): number => Math.min(1, value);

/** The zone a session of a type is counted at when its item names none. */
function zoneOfType(type: SessionType): number {
  if (isHardType(type)) return 4;
  return type === 'recoveryWalk' ? 1 : 2;
}

/**
 * The cardio load of a planned item, the lifter's activity or the planner's own, by the same
 * formula as a logged session; null for lifting, rest and a hard day of anything.
 */
export function plannedCardioLoad(item: PlanItem): CardioLoad | null {
  const activity = activityOf(item);
  const cardio = cardioOf(item);
  const modality = activity?.modality ?? cardio?.modality ?? null;
  if (modality === null) return null;
  const zone =
    activity === null
      ? (cardio?.zone ?? zoneOfType(cardio?.type ?? 'easy'))
      : ZONE_OF_EFFORT[activity.effort];
  const minutes = plannedMinutes(modality, minutesOf(item), activity?.distanceKm ?? null);
  return doseLoad(modality, minutes, weightOfZone(zone));
}

/** What a cardio session, done or planned, asked of the body. */
export function demandOfLoad({ sets, muscles }: CardioLoad): Demand {
  const top = (region: Region): number =>
    Math.max(0, ...[...muscles].filter(([m]) => muscleRegionOf(m) === region).map(([, n]) => n));
  return {
    legs: capped(top('legs') / MAX_SETS),
    upper: capped(Math.max(top('back'), top('shoulders')) / MAX_SETS),
    systemic: capped(sets / MAX_SETS),
  };
}

/** How much a long strength session or hard day adds. */
function sizeBonus(km: number, minutes: number): number {
  if (km >= 15 || minutes >= 90) return 0.3;
  return km >= 10 || minutes >= 60 ? 0.2 : 0;
}

/** A strength session or a hard day of the lifter's own, by its effort and its size. */
function demandOfEffort(activity: OwnActivity, minutes: number | null): Demand {
  const size = sizeBonus(activity.distanceKm ?? 0, minutes ?? 0);
  const load = capped(EFFORT_BASE[activity.effort] + size);
  if (activity.type === 'strength')
    return { legs: load * 0.6, upper: load * 0.6, systemic: load / 2 };
  if (activity.type === 'hardDay')
    return { legs: load * 0.5, upper: load / 3, systemic: capped(load + 0.1) };
  return NOTHING;
}

export function demandOf(item: PlanItem): Demand {
  const activity = activityOf(item);
  if (activity?.isSkipped === true) return NOTHING;
  if (activity !== null && activity.modality === null)
    return demandOfEffort(activity, minutesOf(item));
  if (activity === null && item.kind === 'rest') return NOTHING;
  if (activity === null && item.kind === 'strength')
    return isLegHeavy(item)
      ? { legs: 0.8, upper: 0, systemic: 0.5 }
      : { legs: 0.2, upper: 0.6, systemic: 0.4 };
  const load = plannedCardioLoad(item);
  return load === null ? { legs: 0.2, upper: 0, systemic: 0.2 } : demandOfLoad(load);
}

/** What a key activity keeps free of heavy work before it. */
export type BodyPart = 'legs' | 'upper';
export const BODY_PARTS: readonly BodyPart[] = ['legs', 'upper'];

/** The part an activity loads most; null when it loads neither. */
export function partOf(item: PlanItem): BodyPart | null {
  const { legs, upper } = demandOf(item);
  if (legs <= 0 && upper <= 0) return null;
  return upper > legs ? 'upper' : 'legs';
}

/** Whether lifting is heavy work for the part. */
export const isHeavyFor = ({ regions, legHeavy }: StrengthLoad, part: BodyPart): boolean =>
  part === 'legs' ? legHeavy : regions.has('back') || regions.has('shoulders');
