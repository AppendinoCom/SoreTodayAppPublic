import { muscleRegionOf } from '../stats/muscles.js';
import { daysBetween } from '../stats/period.js';
import type { MuscleRecovery } from '../stats/recovery.js';
import { demandOf, partOf, type BodyPart } from '../week-planner/demand.js';
import { activityOf, isProtected, isRest, isSkipped, type PlanItem } from '../week-planner/item.js';
import { isProtecting, taperShare } from '../week-planner/proposals.js';
import type { BlockChoice } from './conditioning.js';
import type { DoneCardio } from './today.js';

/**
 * What the plans of the next days, and cardio done earlier today, change about a Smart workout
 * (the app's `ahead_plan.dart` and `today_fatigue.dart`).
 */

/** How far ahead a Smart workout looks at the plan. */
export const AHEAD_DAYS = 3;
/** How much a plan counts by how far off it is: tomorrow fully, then half, then a quarter. */
const WEIGHTS: readonly number[] = [0, 1, 0.5, 0.25];
/** From this much protection a part is trained lighter, and from this much with two sets a lift. */
const LIGHTER_FROM = 0.5;
export const MUCH_LIGHTER_FROM = 0.8;
/** With less than this asked of the body, a rest day tomorrow leaves room for a little more. */
const NOTHING_TO_SPARE = 0.3;
/** The most a spared muscle is counted less fresh, so that others are picked first. */
const LESS_FRESH = 0.8;

export interface AheadAdjustment {
  /** How much to spare each part, 0 to 1. */
  legs: number;
  upper: number;
  /** The cardio block instead of the usual one; null keeps the usual. */
  cardio: Extract<BlockChoice, 'zone2' | 'none'> | null;
  /** Rest tomorrow and nothing to spare: a little more today. */
  harder: boolean;
  /** The plan that weighs most, and the part it spares. */
  because: PlanItem | null;
  spared: BodyPart | null;
  /** The cardio done earlier today that weighs most, said instead of a plan. */
  today: DoneCardio | null;
  /** The share of its sets each lift keeps before `race`; 1 keeps them all. */
  taper: number;
  race: PlanItem | null;
}

export const NOTHING_AHEAD: AheadAdjustment = {
  ...{ legs: 0, upper: 0, cardio: null, harder: false, because: null },
  ...{ spared: null, today: null, taper: 1, race: null },
};

export const changesAnything = (ahead: AheadAdjustment): boolean =>
  ahead.legs >= LIGHTER_FROM ||
  ahead.upper >= LIGHTER_FROM ||
  ahead.cardio !== null ||
  ahead.harder ||
  ahead.taper < 1;

/** How much to spare a muscle. */
function protectionOf({ legs, upper }: AheadAdjustment, muscle: string): number {
  const region = muscleRegionOf(muscle);
  if (region === 'legs') return legs;
  return region === 'back' || region === 'shoulders' ? upper : 0;
}

/** The spared muscles counted less fresh, for the choice of what to train. */
export const sparing = (
  ahead: AheadAdjustment,
  recovery: readonly MuscleRecovery[],
): MuscleRecovery[] =>
  recovery.map((each) => ({
    ...each,
    freshness: each.freshness * (1 - LESS_FRESH * protectionOf(ahead, each.muscle)),
  }));

function sparedSets(ahead: AheadAdjustment, muscle: string, sets: number): number {
  const protection = protectionOf(ahead, muscle);
  if (protection >= MUCH_LIGHTER_FROM) return Math.min(sets, 2);
  if (protection >= LIGHTER_FROM) return sets > 2 ? sets - 1 : sets;
  return sets;
}

/**
 * The working sets of a lift of `muscle` that would get `sets`: fewer when it is spared, one more
 * for a leading lift when the day may be harder, and before a race its share of them, one at least.
 */
export function setsFor(
  ahead: AheadAdjustment,
  muscle: string,
  sets: number,
  { isLeading, max }: { isLeading: boolean; max: number },
): number {
  const isSpared = protectionOf(ahead, muscle) >= LIGHTER_FROM;
  const mayGrow = !isSpared && ahead.harder && isLeading && sets < max;
  const kept = mayGrow ? sets + 1 : sparedSets(ahead, muscle, sets);
  return ahead.taper >= 1 ? kept : Math.max(1, Math.round(kept * ahead.taper));
}

/** The sets cut before the nearest race the lifting of `day` tapers for. */
export function beforeRace(
  ahead: AheadAdjustment,
  plans: readonly PlanItem[],
  day: string,
): AheadAdjustment {
  const races = plans.filter(
    (plan) =>
      activityOf(plan)?.importance === 'race' &&
      !isSkipped(plan) &&
      taperShare(daysBetween(day, plan.day)) < 1,
  );
  const [first, ...others] = races;
  if (first === undefined) return ahead;
  const race = others.reduce((near, plan) => (plan.day < near.day ? plan : near), first);
  const taper = taperShare(daysBetween(day, race.day));
  // A rest day tomorrow no longer gives more volume, so it is no reason either.
  return { ...ahead, harder: false, because: ahead.harder ? null : ahead.because, race, taper };
}

/** What one plan asks today to spare, by how near it is and whether it matters. */
function askedBy(plan: PlanItem, day: string): { legs: number; upper: number } {
  const weight = WEIGHTS[daysBetween(day, plan.day)] ?? 0;
  const demand = demandOf(plan);
  const asked = { legs: demand.legs * weight, upper: demand.upper * weight };
  const part = isProtected(plan) && isProtecting(plan, day) ? partOf(plan) : null;
  return part === null ? asked : { ...asked, [part]: Math.max(asked[part], MUCH_LIGHTER_FROM) };
}

/**
 * What the plans of the {@link AHEAD_DAYS} days after `day` ask of it: each part spared by the most
 * any of them asks; legs spared for cardio leave out the cardio block, for lifting they keep it
 * easy; a rest day tomorrow with nothing to spare gives a little more volume.
 */
export function aheadOf(plans: readonly PlanItem[], day: string): AheadAdjustment {
  const near = plans.filter(
    (plan) => !isSkipped(plan) && (WEIGHTS[daysBetween(day, plan.day)] ?? 0) > 0,
  );
  const found = { ...NOTHING_AHEAD };
  let legsFor: PlanItem | null = null;
  let most = 0;
  for (const plan of near) {
    const { legs, upper } = askedBy(plan, day);
    if (legs > found.legs) [found.legs, legsFor] = [legs, plan];
    found.upper = Math.max(found.upper, upper);
    if (Math.max(legs, upper) <= most) continue;
    most = Math.max(legs, upper);
    found.because = plan;
    found.spared = legs >= upper ? 'legs' : 'upper';
  }
  if (found.legs >= LIGHTER_FROM) found.cardio = legsFor?.kind === 'strength' ? 'zone2' : 'none';
  if (found.legs >= LIGHTER_FROM || found.upper >= LIGHTER_FROM) return found;
  const rest = near.find((plan) => isRest(plan) && daysBetween(day, plan.day) === 1) ?? null;
  const harder = rest !== null && found.legs < NOTHING_TO_SPARE && found.upper < NOTHING_TO_SPARE;
  return { ...found, harder, because: harder ? rest : null, spared: null };
}

/** The session of today that asked most of the legs, then the longest. */
function hardestOf(cardio: readonly DoneCardio[]): DoneCardio | null {
  const [first, ...others] = cardio;
  if (first === undefined) return null;
  return others.reduce((best, each) => {
    const byLegs = each.demand.legs - best.demand.legs;
    return byLegs > 0 || (byLegs === 0 && each.seconds > best.seconds) ? each : best;
  }, first);
}

/**
 * Cardio done earlier today counted in full, as a plan of tomorrow would be: a hard or long run
 * spares the legs, a swim the upper body, and any session that covers the day's cardio leaves out
 * the block. A stroll changes nothing.
 */
export function withToday(ahead: AheadAdjustment, cardio: readonly DoneCardio[]): AheadAdjustment {
  const done = hardestOf(cardio);
  if (done === null) return ahead;
  const { legs, upper } = done.demand;
  const spares = Math.max(legs, upper) >= LIGHTER_FROM;
  if (!spares && !cardio.some((each) => each.coversCardio)) return ahead;
  const isLeading =
    Math.max(legs, upper) >= Math.max(ahead.legs, ahead.upper) || !changesAnything(ahead);
  const part: BodyPart = legs >= upper ? 'legs' : 'upper';
  return {
    ...NOTHING_AHEAD,
    legs: Math.max(legs, ahead.legs),
    upper: Math.max(upper, ahead.upper),
    cardio: 'none',
    ...(isLeading
      ? { today: done, spared: spares ? part : null }
      : { because: ahead.because, spared: ahead.spared }),
  };
}

/** The muscles lifted today counted as spent, so that a second session trains others. */
export const spentToday = (
  recovery: readonly MuscleRecovery[],
  trained: ReadonlySet<string>,
): MuscleRecovery[] =>
  recovery.map((each) =>
    trained.has(each.muscle) ? { ...each, freshness: each.freshness * 0.1 } : each,
  );
