import { estimateSlotSeconds } from '../plan/day-estimate.js';
import type { JsonRecord } from '../plan/program-day.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import { muscleRegionOf, REGIONS, type Region } from '../stats/muscles.js';
import type { Focus } from './item.js';

/**
 * What a lifting session tires, as far as the week is concerned (the app's `strength_load.dart`):
 * the big regions it trains and whether the legs carry much of it.
 */
export interface StrengthLoad {
  regions: ReadonlySet<Region>;
  legHeavy: boolean;
}

/** The regions whose muscles need a day between hard sessions. */
export const MAJOR_REGIONS: readonly Region[] = ['chest', 'back', 'shoulders', 'legs'];

/** A region counts for a session from this share of its working sets. */
const REGION_SHARE = 0.2;
/** The legs make a session leg-heavy from this share of its sets. */
const LEG_HEAVY_SHARE = 0.35;

/**
 * Whether two sessions on days in a row would work the same big muscles. Arms and core are left
 * out: push and pull both use the arms, and that is fine on days in a row.
 */
export const clashes = (a: StrengthLoad, b: StrengthLoad): boolean =>
  MAJOR_REGIONS.some((region) => a.regions.has(region) && b.regions.has(region));

const load = (regions: readonly Region[], legHeavy = false): StrengthLoad => ({
  regions: new Set(regions),
  legHeavy,
});

const FOCUS_LOADS: Readonly<Record<Focus, StrengthLoad>> = {
  fullBody: load(REGIONS, true),
  upper: load(['chest', 'back', 'shoulders', 'arms']),
  lower: load(['legs', 'core'], true),
  legs: load(['legs', 'core'], true),
  push: load(['chest', 'shoulders', 'arms']),
  pull: load(['back', 'arms']),
};
export const loadOfFocus = (focus: Focus): StrengthLoad => FOCUS_LOADS[focus];

/** The primary muscles of an exercise; none for one nobody knows. */
export type MusclesOf = (exerciseId: string) => readonly string[];

/**
 * What working sets train, by the primary muscles of their exercises. An exercise without known
 * muscles counts for nothing.
 */
export function loadOfSets(
  worked: readonly { exerciseId: string; sets: number }[],
  musclesOf: MusclesOf,
): StrengthLoad {
  const byRegion = new Map<Region, number>();
  let total = 0;
  for (const { exerciseId, sets } of worked) {
    const muscles = musclesOf(exerciseId);
    if (muscles.length === 0 || sets === 0) continue;
    for (const muscle of muscles) {
      const region = muscleRegionOf(muscle);
      if (region === 'cardio' || region === 'other') continue;
      byRegion.set(region, (byRegion.get(region) ?? 0) + sets / muscles.length);
    }
    total += sets;
  }
  if (total === 0) return load([]);
  return {
    regions: new Set([...byRegion].filter(([, n]) => n / total >= REGION_SHARE).map(([r]) => r)),
    legHeavy: (byRegion.get('legs') ?? 0) / total >= LEG_HEAVY_SHARE,
  };
}

/** What a routine or a program day trains. */
export const loadOfSlots = (slots: readonly JsonRecord[], musclesOf: MusclesOf): StrengthLoad =>
  loadOfSets(
    slots.map((slot) => ({
      exerciseId: String(slot['exercise'] ?? ''),
      sets: plannedSetsOf(slot).filter((set) => set.type !== 'warmup').length,
    })),
    musclesOf,
  );

/** The focus a session that trains `load` reads as; null when it trains nothing known. */
export function focusOfLoad({ regions }: StrengthLoad): Focus | null {
  if (regions.size === 0) return null;
  const hasLegs = regions.has('legs');
  const hasPull = regions.has('back');
  const hasPush = regions.has('chest') || regions.has('shoulders');
  if (hasLegs) return hasPush || hasPull ? 'fullBody' : 'lower';
  if (hasPush === hasPull) return 'upper';
  return hasPush ? 'push' : 'pull';
}

/** Whole minutes a day takes, as the planner writes them (not rounded to five). */
export const minutesOfSlots = (slots: readonly JsonRecord[]): number =>
  Math.round(slots.reduce((sum, slot) => sum + estimateSlotSeconds(slot), 0) / 60);
