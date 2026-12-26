import type { PlannedSet } from '../plan/planned-sets.js';
import { repRangeOf } from '../plan/rep-target.js';
import { isEasy, type ExerciseHistory } from '../tips/exercise-history.js';
import { DELOAD_RIR } from '../workout/previous-values.js';
import type { DoneSet } from '../workout/sheet-types.js';

/**
 * Weights no further apart than this are one weight: a value typed in pounds does not come back
 * from kilograms to the last digit.
 */
export const SAME_WEIGHT_WITHIN = 0.01;

/**
 * How a session went against what its sets aimed for: every planned set made its target, one of
 * those done fell short, or nothing fell short but a planned set was not done. Stopping early says
 * nothing about strength, so it is neither of the other two.
 */
export type SessionResult = 'hit' | 'miss' | 'incomplete';

/**
 * One earlier session of an exercise as the progression rules see it (the app's `RuleSession`):
 * only its working sets, each found by its place in the plan.
 */
export class RuleSession {
  /** When the workout was started, in milliseconds. */
  readonly at: number;
  /** The heaviest working set, in kilograms; 0 when none had a weight. */
  readonly weight: number;
  private readonly working: ReadonlyMap<number, DoneSet>;

  constructor(at: string, sets: readonly DoneSet[]) {
    const working = sets.filter(({ type }) => type === 'working');
    this.at = Date.parse(at);
    this.working = new Map(working.map((set) => [set.index, set]));
    this.weight = Math.max(0, ...[...this.working.values()].map(({ weight }) => weight ?? 0));
  }

  /** Without a working set, or with nothing but deload sets, there is nothing to judge. */
  get counts(): boolean {
    return [...this.working.values()].some(({ rir }) => (rir ?? 0) < DELOAD_RIR);
  }

  /** The sets done of the first `count` planned ones. */
  done(count: number): DoneSet[] {
    return this.places(count).flatMap((set) => set ?? []);
  }

  /** The reps of the first `count` planned sets, 0 for one not done. */
  reps(count: number): number[] {
    return this.places(count).map((set) => set?.reps ?? 0);
  }

  /** Whether each of the first `count` planned sets was done. */
  isComplete(count: number): boolean {
    return this.done(count).length === count;
  }

  /** The result over the first `count` planned sets; `makes` tells whether a set done was enough. */
  judge(count: number, makes: (set: DoneSet, index: number) => boolean): SessionResult {
    const isShort = this.places(count).some(
      (set, index) => set !== undefined && !makes(set, index),
    );
    if (isShort) return 'miss';
    return this.isComplete(count) ? 'hit' : 'incomplete';
  }

  /**
   * The result against the reps each planned set aims for. A set also has to be as heavy as the
   * session: reps made with less weight do not earn more of it.
   */
  against(targets: readonly number[]): SessionResult {
    return this.judge(
      targets.length,
      ({ weight, reps }, index) =>
        (weight ?? 0) >= this.weight - SAME_WEIGHT_WITHIN && (reps ?? 0) >= (targets[index] ?? 0),
    );
  }

  private places(count: number): (DoneSet | undefined)[] {
    return Array.from({ length: count }, (_, index) => this.working.get(index));
  }
}

/** The sessions a progression rule goes by, oldest first: one that was meant to be easy is no failure. */
export const ruleSessions = ({ sessions }: ExerciseHistory): RuleSession[] =>
  sessions
    .filter((session) => !isEasy(session))
    .map(({ at, sets }) => new RuleSession(at, sets))
    .filter(({ counts }) => counts)
    .sort((a, b) => a.at - b.at);

/**
 * The number of reps each working set aims for, one end of its range. A set planned in words
 * (`AMRAP`) aims for the first number among the others; null when the plan has no number.
 */
export function targetsOf(working: readonly PlannedSet[], end: 'min' | 'max'): number[] | null {
  const numbers = working.map((set) => repRangeOf(set['reps'])?.[end] ?? null);
  const spare = numbers.find((number) => number !== null) ?? null;
  return spare === null ? null : numbers.map((number) => number ?? spare);
}
