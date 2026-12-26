import { localDay, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { addDays } from '../plan/week-plan.js';
import { creditedSets } from '../stats/credited-sets.js';
import type { InfoOf, LogWorkout } from '../stats/log.js';
import { canonicalMuscle } from '../stats/muscles.js';
import { freshnessFrom, type MuscleRecovery } from '../stats/recovery.js';
import type { PlannerProfile } from '../week-planner/candidates.js';
import type { Focus } from '../week-planner/item.js';
import {
  FOCUS_NEEDS,
  focusFreshness,
  isCompoundNeed,
  JUDGED_NEEDS,
  type FocusNeed,
} from './focus.js';

/** What a session is about and why (the app's `session_target.dart`). */

/** What the lifter wants to train: left to the split and recovery, a day of a split, or muscles. */
export type SessionChoice =
  | { kind: 'auto' }
  | { kind: 'focus'; focus: Focus }
  /** Picked by hand, the most important first. */
  | { kind: 'muscles'; muscles: readonly string[] };

/** A muscle the session trains and why. */
export interface TargetMuscle {
  muscle: string;
  /** From 0 to 1. */
  freshness: number;
  /** Hard sets in the last seven days, and how many a week the goal asks for. */
  weeklySets: number;
  weeklyTarget: number;
  lastTrainedAt: string | null;
}

export interface SessionTarget {
  /** The day of a split; null for muscles picked by hand. */
  focus: Focus | null;
  needs: FocusNeed[];
  muscles: TargetMuscle[];
}

/** Hard sets each muscle got on the lifter's last seven days, today included. */
export function weeklySetsOf(
  workouts: readonly LogWorkout[],
  infoOf: InfoOf,
  now: Date,
  calendar: LifterCalendar,
): Map<string, number> {
  const today = localDay(now, calendar);
  const first = addDays(today, -6);
  const recent = workouts.filter(({ startedAt }) => {
    const day = localDay(startedAt, calendar);
    return day >= first && day <= today;
  });
  return creditedSets(recent, infoOf);
}

const SPLIT_DAYS: Readonly<Record<PlannerProfile['split'], readonly [Focus, ...Focus[]]>> = {
  fullBody: ['fullBody'],
  upperLower: ['upper', 'lower'],
  pushPullLegs: ['push', 'pull', 'legs'],
};

interface Situation {
  split: PlannerProfile['split'];
  /** How fresh the choice takes the muscles to be, the plans ahead counted. */
  recovery: readonly MuscleRecovery[];
  weeklySets: ReadonlyMap<string, number>;
  weeklyTarget: number;
}

const setsOf = ({ weeklySets }: Situation, muscle: string): number =>
  weeklySets.get(canonicalMuscle(muscle)) ?? 0;

/** The day of the split whose muscles are freshest and furthest behind; of equals the earlier. */
function bestDay(situation: Situation): Focus {
  const freshnessOf = freshnessFrom(situation.recovery);
  const [first, ...others] = SPLIT_DAYS[situation.split];
  const scoreOf = (day: Focus): number => {
    const needs = FOCUS_NEEDS[day].slice(0, JUDGED_NEEDS);
    const deficits = needs.map(({ muscles: [main] }) =>
      Math.max(0, 1 - setsOf(situation, main) / situation.weeklyTarget),
    );
    const deficit = deficits.reduce((sum, value) => sum + value, 0) / needs.length;
    return 0.6 * focusFreshness(day, freshnessOf) + 0.4 * deficit;
  };
  let best = { day: first, score: scoreOf(first) };
  for (const day of others) {
    const score = scoreOf(day);
    if (score > best.score + 0.02) best = { day, score };
  }
  return best.day;
}

const sameFamilies = (a: FocusNeed, b: FocusNeed): boolean =>
  a.families.length === b.families.length && a.families.every((each) => b.families.includes(each));

/** The big lift the focus tables know for a muscle, a small one, and a third of any movement. */
function needsOfMuscle(muscle: string): FocusNeed[] {
  const known: FocusNeed[] = [];
  for (const need of Object.values(FOCUS_NEEDS).flat())
    if (
      canonicalMuscle(need.muscles[0]) === muscle &&
      !known.some((each) => sameFamilies(each, need))
    )
      known.push(need);
  const any: FocusNeed = { muscles: [muscle], families: [] };
  const big = known.find(isCompoundNeed);
  const small = known.find((need) => !isCompoundNeed(need));
  return [...(big === undefined ? [] : [big]), small ?? any, any];
}

/** Muscles in turn, so that with little time each still gets its big lift first. */
export function needsForMuscles(muscles: readonly string[]): FocusNeed[] {
  const perMuscle = muscles.map((muscle) => needsOfMuscle(canonicalMuscle(muscle)));
  const rounds = Math.max(0, ...perMuscle.map((needs) => needs.length));
  return Array.from({ length: rounds }, (_, round) =>
    perMuscle.flatMap((needs) => needs[round] ?? []),
  ).flat();
}

/** What to train; `real` is how fresh the muscles really are, which is what the lifter is shown. */
export function targetSession(
  choice: SessionChoice,
  situation: Situation,
  real: readonly MuscleRecovery[],
): SessionTarget {
  const focus =
    choice.kind === 'muscles' ? null : choice.kind === 'focus' ? choice.focus : bestDay(situation);
  const needs =
    choice.kind === 'muscles' ? needsForMuscles(choice.muscles) : [...FOCUS_NEEDS[focus!]];
  const freshnessOf = freshnessFrom(real);
  // Each muscle once, under the first of its names.
  const mains = new Map<string, string>();
  for (const { muscles } of needs) {
    const key = canonicalMuscle(muscles[0]);
    if (!mains.has(key)) mains.set(key, muscles[0]);
  }
  return {
    ...{ focus, needs },
    muscles: [...mains].map(([key, muscle]) => ({
      muscle,
      freshness: freshnessOf(muscle),
      weeklySets: setsOf(situation, muscle),
      weeklyTarget: situation.weeklyTarget,
      lastTrainedAt: real.find((each) => each.muscle === key)?.lastTrainedAt ?? null,
    })),
  };
}
