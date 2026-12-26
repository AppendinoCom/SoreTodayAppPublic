import { isCompoundFamily } from '../library/movement.js';
import { sumBy } from '../stats/log.js';
import {
  atLeast,
  atMost,
  finding,
  mostSetsFirst,
  orOnTarget,
  wholeSets,
  type Band,
  type Finding,
  type RepBand,
} from './finding.js';
import {
  MOVEMENT_PATTERNS,
  patternOf,
  pushPullSideOf,
  quadHingeSideOf,
  type BalanceSide,
  type MovementPattern,
  type SideOf,
} from './patterns.js';
import { planStandardFor, type CheckSettings } from './standards.js';
import { causeOf, isMuscleWork, slotsOfWeek, type SlotTally, type WeekTally } from './tally.js';

/** Movements, balances and reps of a week (`app/lib/domain/analysis/pattern_checks.dart`). */

/** Weekly sets of each movement; exercises that are not classified are left out. */
export function patternSets(tally: WeekTally): { pattern: MovementPattern; sets: number }[] {
  const slots = slotsOfWeek(tally).filter(isMuscleWork);
  return MOVEMENT_PATTERNS.map((pattern) => ({
    pattern,
    sets: sumBy(
      slots.filter(({ family }) => family !== null && patternOf(family) === pattern),
      (slot) => slot.workSets * tally.perWeek,
    ),
  }));
}

/** Missing this many movements or more holds a plan back. */
const MANY_MISSING = 3;

/** Every basic movement in the week at least once. */
export function patternFindings(tally: WeekTally): Finding[] {
  const missing = patternSets(tally).filter(({ sets }) => sets <= 0);
  const status = missing.length >= MANY_MISSING ? 'holdingBack' : 'worthALook';
  return orOnTarget(
    'movementPatterns',
    missing.map(({ pattern }) =>
      finding({
        kind: 'movementPatterns',
        ...{ status, pattern },
        deviation: 'missing',
        fix: { kind: 'addPattern', pattern },
      }),
    ),
    { value: MOVEMENT_PATTERNS.length - missing.length },
  );
}

/** Two sides of the week's work, and how much of the second goes with one set of the first. */
export interface Balance {
  kind: 'pushPullBalance' | 'quadHingeBalance';
  first: BalanceSide;
  second: BalanceSide;
  sideOf: SideOf;
  /** No research standard exists for either; these are common coaching ranges. */
  guideline: { min: number; max: number } & Band;
}

export const BALANCES: readonly Balance[] = [
  {
    kind: 'pushPullBalance',
    ...{ first: 'push', second: 'pull', sideOf: pushPullSideOf },
    guideline: { min: 0.8, max: 1.5 },
  },
  {
    kind: 'quadHingeBalance',
    ...{ first: 'quad', second: 'hinge', sideOf: quadHingeSideOf },
    guideline: { min: 0.6, max: 1.5 },
  },
];

/** Weekly sets on each side of a balance. */
export function balanceSets(tally: WeekTally, { first, second, sideOf }: Balance) {
  const slots = slotsOfWeek(tally).filter(isMuscleWork);
  const setsOf = (side: BalanceSide) =>
    sumBy(
      slots.filter(({ family }) => family !== null && sideOf(family) === side),
      (slot) => slot.workSets * tally.perWeek,
    );
  return { first: setsOf(first), second: setsOf(second) };
}

export function balanceFindings(tally: WeekTally, balance: Balance): Finding[] {
  const { kind, guideline, sideOf } = balance;
  const { first: a, second: b } = balanceSets(tally, balance);
  const causes = mostSetsFirst(
    slotsOfWeek(tally)
      .filter(({ family, workSets }) => family !== null && sideOf(family) !== null && workSets > 0)
      .map((slot) => causeOf(slot, slot.workSets * tally.perWeek)),
  );
  const said = { kind, value: a, secondValue: b, target: guideline, causes };
  const off = (deviation: 'low' | 'high', side: BalanceSide, sets: number) => [
    finding({
      ...{ ...said, deviation, status: 'worthALook' },
      fix: { kind: 'addBalanceSets', side, sets: wholeSets(sets) },
    }),
  ];
  if (a + b > 0 && b < a * guideline.min) return off('low', balance.second, a * guideline.min - b);
  if (a + b > 0 && b > a * guideline.max) return off('high', balance.first, b / guideline.max - a);
  return [finding(said)];
}

/** How many working sets are heavy, moderate and light. */
export type RepMix = Readonly<Record<RepBand, number>>;

export function repMixOf(slots: readonly SlotTally[]): RepMix {
  const bands = slots.flatMap((slot) => slot.repBands);
  const count = (band: RepBand) => bands.filter((each) => each === band).length;
  return { heavy: count('heavy'), moderate: count('moderate'), light: count('light') };
}

const heavyShareOf = ({ heavy, moderate, light }: RepMix): number =>
  heavy === 0 ? 0 : heavy / (heavy + moderate + light);

/**
 * The reps against the goal: not mostly very heavy for muscle and fitness, some heavy work on the
 * big lifts for strength.
 */
export function repMixFindings(tally: WeekTally, s: CheckSettings): Finding[] {
  const { maxHeavyShare: ceiling, minHeavyShare: floor } = planStandardFor(s);
  const slots = slotsOfWeek(tally);
  const kind = 'repRangeMix';
  const share = heavyShareOf(repMixOf(slots));
  if (ceiling !== null && share > ceiling) {
    const fix = { kind: 'addRepBand', band: 'moderate' } as const;
    const said = { status: 'worthALook', deviation: 'high' } as const;
    return [finding({ kind, ...said, value: share, target: atMost(ceiling), fix })];
  }
  const big = slots.filter(({ family }) => family !== null && isCompoundFamily(family));
  const heavy = heavyShareOf(repMixOf(big));
  if (floor !== null && heavy < floor && big.some((slot) => slot.repBands.length > 0)) {
    const none = { status: 'holdingBack', deviation: 'missing' } as const;
    const few = { status: 'worthALook', deviation: 'low' } as const;
    const fix = { kind: 'addRepBand', band: 'heavy' } as const;
    const said = heavy === 0 ? none : few;
    return [finding({ kind, ...said, value: heavy, target: atLeast(floor), fix })];
  }
  return [finding({ kind, value: share })];
}
