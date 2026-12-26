import type { BalanceSide, KeyLift, MovementPattern } from './patterns.js';

/**
 * What a check of a plan found (`app/lib/domain/analysis/finding.dart`, `analysis_status.dart`,
 * `fix_hint.dart`): numbers and types only, `finding-text.ts` puts them in words.
 */

/** How a check came out, from best to worst. */
export const CHECK_STATUSES = ['onTarget', 'worthALook', 'holdingBack'] as const;
export type CheckStatus = (typeof CHECK_STATUSES)[number];

const rankOf = (status: CheckStatus): number => CHECK_STATUSES.indexOf(status);
export const isWorse = (a: CheckStatus, b: CheckStatus): boolean => rankOf(a) > rankOf(b);
export const worstOf = (statuses: Iterable<CheckStatus>): CheckStatus =>
  [...statuses].reduce<CheckStatus>((worst, s) => (isWorse(s, worst) ? s : worst), 'onTarget');

/** What a plan is checked for, in the order findings of one status are told. */
export const CHECK_KINDS = [
  'keyLift',
  'muscleVolume',
  'muscleFrequency',
  'movementPatterns',
  'pushPullBalance',
  'quadHingeBalance',
  'repRangeMix',
  'backToBack',
  'sessionMuscleSets',
  'sessionWorkload',
  'sessionTime',
  'progression',
  'deload',
  'effortTargets',
] as const;
export type CheckKind = (typeof CHECK_KINDS)[number];

/** A check without a research standard: its range is a guideline and it never holds a plan back. */
export const isGuideline = (kind: CheckKind): boolean =>
  kind === 'pushPullBalance' || kind === 'quadHingeBalance';

/** A target range; either end may be open. */
export interface Band {
  min: number | null;
  max: number | null;
}
export const atLeast = (min: number): Band => ({ min, max: null });
export const atMost = (max: number): Band => ({ min: null, max });

/** Which way a number misses its target; `missing` is not in the plan at all. */
export const DEVIATIONS = ['none', 'low', 'high', 'missing'] as const;
export type Deviation = (typeof DEVIATIONS)[number];

/** One exercise of one day that feeds a number, and with how many sets. */
export interface Cause {
  dayId: string;
  slotId: string;
  exerciseId: string;
  /** Fractional for helper muscles and set extensions; per week where the number is weekly. */
  sets: number;
}
export const mostSetsFirst = (causes: readonly Cause[]): Cause[] =>
  [...causes].sort((a, b) => b.sets - a.sets);

/** How heavy a set is by its target reps: up to five, six to twelve, more. */
export type RepBand = 'heavy' | 'moderate' | 'light';

/** What would fix a finding. */
export type FixHint =
  | { kind: 'addMuscleSets'; muscle: string; sets: number }
  | { kind: 'removeMuscleSets'; muscle: string; sets: number }
  | { kind: 'spreadMuscle'; muscle: string; days: number }
  | { kind: 'moveSetsToAnotherDay'; muscle: string; dayId: string; sets: number }
  | { kind: 'spaceDaysApart'; muscle: string; firstDayId: string; nextDayId: string }
  | { kind: 'addPattern'; pattern: MovementPattern }
  | { kind: 'addBalanceSets'; side: BalanceSide; sets: number }
  | { kind: 'addRepBand'; band: RepBand }
  | { kind: 'trimSets'; dayId: string; sets: number }
  | { kind: 'trimMinutes'; dayId: string; minutes: number }
  | { kind: 'addKeyLift'; lift: KeyLift }
  | { kind: 'addKeyLiftSets'; lift: KeyLift; exerciseId: string; sets: number }
  | { kind: 'addKeyLiftDays'; lift: KeyLift; exerciseId: string; days: number }
  | { kind: 'addProgression' }
  | { kind: 'addDeloadWeek'; everyWeeks: number }
  | { kind: 'lightenDeload'; weekNumber: number }
  | { kind: 'setEffortTargets' };

/** What a check found about one thing: a muscle, a movement, a lift, a day or the whole plan. */
export interface Finding {
  kind: CheckKind;
  status: CheckStatus;
  deviation: Deviation;
  muscle: string | null;
  pattern: MovementPattern | null;
  lift: KeyLift | null;
  /** The day it is about; the first of two for days in a row. */
  dayId: string | null;
  otherDayId: string | null;
  /** The measured number: weekly sets, days a week, minutes, a share, by its kind. */
  value: number;
  /** The other side of a balance, the second day's sets, the days a main lift is trained. */
  secondValue: number | null;
  target: Band | null;
  /** What feeds `value`, most first. */
  causes: Cause[];
  fix: FixHint | null;
  /** The program weeks (from 1) it shows in; empty for a week or a session on its own. */
  weeks: number[];
  /** The program week its numbers are from. */
  week: number | null;
}

const NOTHING = {
  status: 'onTarget',
  deviation: 'none',
  muscle: null,
  pattern: null,
  lift: null,
  dayId: null,
  otherDayId: null,
  value: 0,
  secondValue: null,
  target: null,
  causes: [],
  fix: null,
  weeks: [],
  week: null,
} satisfies Omit<Finding, 'kind'>;

/** A finding from what it has to say; without a status it is on target. */
export const finding = (said: Partial<Finding> & Pick<Finding, 'kind'>): Finding => ({
  ...NOTHING,
  ...said,
});

/** `findings`, or the one that says all is well when there are none. */
export const orOnTarget = (
  kind: CheckKind,
  findings: readonly Finding[],
  said: Partial<Finding> = {},
): Finding[] => (findings.length === 0 ? [finding({ kind, ...said })] : [...findings]);

/** What tells two findings of one check apart. */
export const keyOf = (f: Finding): string =>
  [f.kind, f.muscle, f.pattern, f.lift, f.dayId, f.otherDayId].map((part) => part ?? '').join('|');

/** Worst first; within a status in check order, as found. */
export const worstFirst = (findings: readonly Finding[]): Finding[] =>
  [...findings].sort(
    (a, b) =>
      rankOf(b.status) - rankOf(a.status) ||
      CHECK_KINDS.indexOf(a.kind) - CHECK_KINDS.indexOf(b.kind),
  );

/**
 * One finding of each check and subject, the worst: a cycle can hold the same day twice, and what
 * is said of it is said once.
 */
export function onePerSubject(findings: readonly Finding[]): Finding[] {
  const kept = new Map<string, Finding>();
  for (const found of findings) {
    const other = kept.get(keyOf(found));
    if (other === undefined || rankOf(found.status) > rankOf(other.status))
      kept.set(keyOf(found), found);
  }
  return [...kept.values()];
}

/**
 * A number as it is said beside a band: whole or halves, but to a tenth where that would put a
 * number outside the band on its edge ("9.8 sets", not "10 sets", below 10–20).
 */
export function besideBand(value: number, band: Band | null): number {
  const halves = Math.round(value * 2) / 2;
  const { min, max } = band ?? atLeast(0);
  if (min !== null && value < min && halves >= min) return Math.floor(value * 10) / 10;
  if (max !== null && value > max && halves <= max) return Math.ceil(value * 10) / 10;
  return halves;
}

/** Whole sets, at least one. */
export const wholeSets = (sets: number): number => Math.max(1, Math.ceil(sets));
