import type { WeightGrid } from '../loads/weight-grid.js';
import type { PlannedSet } from '../plan/planned-sets.js';
import type { ExerciseHistory } from '../tips/exercise-history.js';
import { MISS_LIMITS, missRunAfter, RESET_SHARE } from './miss-run.js';
import type { ProgressionRule } from './progression-rule.js';
import type { RuleOutcome, RuleStep } from './rule-step.js';
import {
  ruleSessions,
  SAME_WEIGHT_WITHIN,
  targetsOf,
  type RuleSession,
  type SessionResult,
} from './rule-sessions.js';
import { timeStep } from './time-step.js';

/** The reps in Greyskull's last set that earn a double step. */
const DOUBLE_STEP_AT = 10;

/** What a rule judges: the plan of the exercise and its sessions, oldest first, at least one. */
interface Course {
  working: readonly PlannedSet[];
  sessions: readonly RuleSession[];
  last: RuleSession;
  grid: WeightGrid;
}

/**
 * What a rule asks for in the next session of an exercise (the app's `nextRuleStep`; both read
 * `fixtures/rule-steps.json`). Nothing about a rule is stored: the misses in a row, and the target
 * of an exercise without a weight or by time, come from going through the sessions from the oldest.
 *
 * Null when the rule has nothing to say: no rule, no working set, no session that counts, or a plan
 * without the numbers the rule needs.
 */
export function nextRuleStep(input: {
  rule: ProgressionRule;
  /** The planned working sets. */
  working: readonly PlannedSet[];
  history: ExerciseHistory;
  grid: WeightGrid;
}): RuleStep | null {
  const { rule, working, history, grid } = input;
  if (rule === 'none' || working.length === 0) return null;
  const sessions = ruleSessions(history);
  const last = sessions.at(-1);
  if (last === undefined) return null;
  if (rule === 'time') return timeStep(working, sessions);
  const course = { working, sessions, last, grid };
  if (last.weight <= 0) return repsStep(rule, course);
  return rule === 'double' ? rangeStep(course) : weightStep(rule, course);
}

/** Linear and Greyskull: weight after every session that made its reps. */
function weightStep(rule: 'linear' | 'greyskull', course: Course): RuleStep | null {
  const { working, sessions, last, grid } = course;
  const targets = targetsOf(working, 'min');
  if (targets === null) return null;

  const missLimit = MISS_LIMITS[rule];
  let misses = 0;
  let result: SessionResult = 'incomplete';
  for (const session of sessions) {
    result = session.against(targets);
    misses = missRunAfter(misses, result, missLimit);
  }
  const openReps = last.reps(targets.length).at(-1) ?? 0;
  const isDouble = rule === 'greyskull' && openReps >= DOUBLE_STEP_AT;
  const missed = misses === missLimit ? 'reset' : 'hold';
  const outcome: RuleOutcome =
    result === 'hit' ? (isDouble ? 'doubleUp' : 'up') : result === 'miss' ? missed : 'hold';
  return {
    ...{ rule, outcome, misses, missLimit },
    ...{ weight: weightAfter(outcome, last.weight, grid), baseWeight: last.weight },
    ...{ repsMin: null, repsMax: null, seconds: null, baseSeconds: null },
    reached: outcome === 'doubleUp' ? openReps : Math.min(...targets),
  };
}

/**
 * Double progression: reps up to the top of the range, then weight. Its misses are stalls, sessions
 * that brought no rep more at the same weight.
 */
function rangeStep({ working, sessions, last, grid }: Course): RuleStep | null {
  const tops = targetsOf(working, 'max');
  const [bottom] = targetsOf(working, 'min') ?? [];
  const [top] = tops ?? [];
  if (tops === null || bottom === undefined || top === undefined) return null;

  const missLimit = MISS_LIMITS.double;
  const misses = stallsIn(sessions, tops, missLimit);
  const isAtTop = last.against(tops) === 'hit';
  const outcome: RuleOutcome = isAtTop ? 'up' : misses === missLimit ? 'reset' : 'climb';
  const climbed = Math.min(top, Math.max(bottom, fewestReps(last, tops.length) + 1));
  const aim = outcome === 'climb' ? climbed : bottom;
  return {
    rule: 'double',
    ...{ outcome, misses, missLimit },
    ...{ weight: weightAfter(outcome, last.weight, grid), baseWeight: last.weight },
    ...{ repsMin: aim, repsMax: aim, seconds: null, baseSeconds: null },
    reached: Math.min(...tops),
  };
}

/** The run of stalls the sessions end with. */
function stallsIn(
  sessions: readonly RuleSession[],
  tops: readonly number[],
  missLimit: number,
): number {
  let stalls = 0;
  let before: RuleSession | null = null;
  for (const session of sessions) {
    // A session cut short has fewer reps for another reason than strength: it is not compared, and
    // the next one is compared with the last full one.
    const isFull = session.isComplete(tops.length);
    const isStall =
      isFull &&
      before !== null &&
      session.against(tops) !== 'hit' &&
      isNoBetter(session, before, tops.length);
    stalls = missRunAfter(stalls, !isFull ? 'incomplete' : isStall ? 'miss' : 'hit', missLimit);
    if (isFull) before = session;
  }
  return stalls;
}

/** The same weight as the session before and no more reps over the planned sets together. */
function isNoBetter(session: RuleSession, before: RuleSession, count: number): boolean {
  const total = (of: RuleSession) => of.reps(count).reduce((sum, reps) => sum + reps, 0);
  return (
    Math.abs(session.weight - before.weight) <= SAME_WEIGHT_WITHIN &&
    total(session) <= total(before)
  );
}

/**
 * Any of the weight rules on an exercise done without one: there is nothing to load, so it goes up
 * by a rep at a time and never resets. The target starts at the plan's reps or, where the plan has
 * no number, at the weakest set of the first session.
 */
function repsStep(rule: ProgressionRule, { working, sessions }: Course): RuleStep {
  const count = working.length;
  let target = targetsOf(working, 'min')?.[0] ?? fewestReps(sessions[0], count);
  // The target last made; the first one until then.
  let reached = target;
  let outcome: RuleOutcome = 'repsHold';
  for (const session of sessions) {
    const asked = target;
    const isHit = session.judge(count, ({ reps }) => (reps ?? 0) >= asked) === 'hit';
    outcome = isHit ? 'repsUp' : 'repsHold';
    if (isHit) reached = asked;
    if (isHit) target = asked + 1;
  }
  return {
    ...{ rule, outcome, misses: 0, missLimit: null },
    ...{ weight: null, baseWeight: null, seconds: null, baseSeconds: null },
    ...{ repsMin: target, repsMax: target, reached },
  };
}

/** The reps of the weakest of the planned sets that was done; 0 when none was. */
function fewestReps(session: RuleSession | undefined, count: number): number {
  const reps = session?.done(count).map((set) => set.reps ?? 0) ?? [];
  return reps.length === 0 ? 0 : Math.min(...reps);
}

function weightAfter(outcome: RuleOutcome, weight: number, grid: WeightGrid): number {
  if (outcome === 'up') return heavier(weight, grid, 1);
  if (outcome === 'doubleUp') return heavier(weight, grid, 2);
  return outcome === 'reset' ? lighter(weight, grid) : weight;
}

/**
 * Some steps over a weight, and in any case a heavier one: where the gym's weights lie further
 * apart than a step, the next one it has.
 */
function heavier(weight: number, grid: WeightGrid, steps: number): number {
  const next = grid.nearest(weight + steps * grid.step);
  return next > weight + SAME_WEIGHT_WITHIN ? next : grid.above(weight);
}

/**
 * A weight after a reset. Ten per cent of a light one rounds back to itself, then it is the next
 * lighter one; the lightest there is stays.
 */
function lighter(weight: number, grid: WeightGrid): number {
  const next = grid.nearest(weight * RESET_SHARE);
  return next < weight - SAME_WEIGHT_WITHIN ? next : (grid.below(weight) ?? weight);
}
