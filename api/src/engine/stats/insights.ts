import { localWeekStart, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { addDays } from '../plan/week-plan.js';
import { longestRun, trainedWeeks, weekStartsBetween } from './activity-year.js';
import type { ExerciseTrend } from './strength-trend.js';
import { groupBy, sumBy } from './log.js';
import { gradedAs } from './muscle-load.js';
import type { MuscleOverTime } from './muscle-period.js';
import { daysBetween, isWithin, type StatsPeriod } from './period.js';
import type { RecordEvent } from './records.js';
import type { WorkoutFacts } from './training-series.js';

/**
 * What stands out in the log: facts with a number each, never advice. Each has a threshold below;
 * what does not reach it is not told.
 */

/** A lift is told about from this change of its estimated max on, up or down. */
const TELLING_CHANGE = 0.03;
/** A lift stalls when its best estimate is this old and it was trained this often since. */
const STALLED_WEEKS = 4;
const STALLED_SESSIONS = 4;
/** …and it is still being trained. */
const STALLED_TRAINED_WITHIN_DAYS = 14;
const MOST_STALLED = 3;
/** A muscle worth telling about had this many sets a week; the drop falls to this share of them. */
const DROP_FROM_SETS = 4;
const DROP_TO_SHARE = 0.6;
/** A muscle trained on purpose is idle after this many days, and forgotten after so many. */
const IDLE_DAYS = 14;
const IDLE_FORGOTTEN_DAYS = 84;
const MOST_IDLE = 2;
/** The least weeks in a row, and the least trained weeks before one can be the best. */
const RUN_WEEKS = 4;
const BEST_WEEK_OF = 4;

export interface StalledLift {
  exerciseId: string;
  /** The best estimate and when it was reached. */
  best: number;
  since: string;
  weeks: number;
  sessionsSince: number;
}

export type Insight =
  | { kind: 'biggest_gain'; trend: ExerciseTrend }
  | { kind: 'biggest_loss'; trend: ExerciseTrend }
  | ({ kind: 'stalled' } & StalledLift)
  | { kind: 'new_records'; records: number; exercises: number; top: RecordEvent }
  | { kind: 'muscle_drop'; muscle: string; setsPerWeek: number; before: number }
  | { kind: 'muscle_idle'; muscle: string; days: number; lastTrainedOn: string }
  | { kind: 'longest_run'; weeks: number; endsWith: string; isRunning: boolean }
  | { kind: 'record_week'; weekStart: string; volume: number; previous: number };

/** The estimated max of a session of a lift, normal weeks only. */
export interface EstimatePoint {
  at: string;
  value: number;
}

export interface InsightInput {
  period: StatsPeriod;
  /** The trends of the lifts between the halves of the period. */
  trends: readonly ExerciseTrend[];
  /** The estimates of every lift over the whole log, oldest first. */
  estimates: ReadonlyMap<string, readonly EstimatePoint[]>;
  events: readonly RecordEvent[];
  muscles: readonly MuscleOverTime[];
  /** Every workout of the log. */
  workouts: readonly WorkoutFacts[];
  calendar: LifterCalendar;
  dayOf: (moment: string) => string;
}

function strengthInsights(trends: readonly ExerciseTrend[]): Insight[] {
  const lifts = trends
    .filter((trend) => trend.measure === 'oneRepMax')
    .sort((a, b) => b.change - a.change);
  const best = lifts[0];
  const worst = lifts.at(-1);
  return [
    ...(best !== undefined && best.change >= TELLING_CHANGE
      ? [{ kind: 'biggest_gain' as const, trend: best }]
      : []),
    ...(worst !== undefined && worst.change <= -TELLING_CHANGE
      ? [{ kind: 'biggest_loss' as const, trend: worst }]
      : []),
  ];
}

/** Lifts still trained whose best estimate was not beaten for weeks, the longest first. */
export function stalledLifts(
  { estimates, period, dayOf }: Pick<InsightInput, 'estimates' | 'period' | 'dayOf'>,
  limit = MOST_STALLED,
): StalledLift[] {
  return [...estimates]
    .flatMap(([exerciseId, points]) => {
      const last = points.at(-1);
      const best = points.reduce<EstimatePoint | null>(
        (top, point) => (top === null || point.value > top.value ? point : top),
        null,
      );
      if (last === undefined || best === null) return [];
      const weeks = Math.floor(daysBetween(dayOf(best.at), period.to) / 7);
      const sessionsSince = points.filter((point) => point.at > best.at).length;
      const isTrained = daysBetween(dayOf(last.at), period.to) <= STALLED_TRAINED_WITHIN_DAYS;
      return isTrained && weeks >= STALLED_WEEKS && sessionsSince >= STALLED_SESSIONS
        ? [{ exerciseId, best: best.value, since: best.at, weeks, sessionsSince }]
        : [];
    })
    .sort((a, b) => b.weeks - a.weeks || b.sessionsSince - a.sessionsSince)
    .slice(0, limit);
}

/** How telling a kind of record is, the most first. */
const RECORD_RANK = ['oneRepMax', 'weight', 'pace', 'distance', 'reps', 'duration', 'volume'];

function recordInsight({ events, period, dayOf }: InsightInput): Insight[] {
  const own = events.filter((event) => isWithin(dayOf(event.startedAt), period));
  const [top] = [...own].sort(
    (a, b) =>
      RECORD_RANK.indexOf(a.kind) - RECORD_RANK.indexOf(b.kind) ||
      Math.abs(b.value / b.previous - 1) - Math.abs(a.value / a.previous - 1),
  );
  if (top === undefined) return [];
  const exercises = new Set(own.map((event) => event.exerciseId)).size;
  return [{ kind: 'new_records', records: own.length, exercises, top }];
}

function muscleInsights({ muscles }: InsightInput): Insight[] {
  const [drop] = muscles
    .flatMap(({ muscle, now, before }) =>
      before !== null && before.setsPerWeek >= DROP_FROM_SETS
        ? [{ muscle, setsPerWeek: now.setsPerWeek, before: before.setsPerWeek }]
        : [],
    )
    .filter(({ setsPerWeek, before }) => setsPerWeek > 0 && setsPerWeek <= before * DROP_TO_SHARE)
    .sort((a, b) => a.setsPerWeek / a.before - b.setsPerWeek / b.before);
  const idle = muscles
    .flatMap(({ muscle, daysSince, lastTrainedOn }) =>
      gradedAs(muscle) !== null &&
      daysSince !== null &&
      lastTrainedOn !== null &&
      daysSince >= IDLE_DAYS &&
      daysSince <= IDLE_FORGOTTEN_DAYS
        ? [{ kind: 'muscle_idle' as const, muscle, days: daysSince, lastTrainedOn }]
        : [],
    )
    .sort((a, b) => b.days - a.days)
    .slice(0, MOST_IDLE);
  return [...(drop === undefined ? [] : [{ kind: 'muscle_drop' as const, ...drop }]), ...idle];
}

function weekInsights({ workouts, calendar, period }: InsightInput): Insight[] {
  const first = workouts.map((workout) => workout.day).sort()[0];
  if (first === undefined) return [];
  const thisWeek = localWeekStart(period.to, calendar);
  const starts = weekStartsBetween(localWeekStart(first, calendar), thisWeek);
  const run = longestRun(starts, trainedWeeks(workouts, calendar));
  const isRunning = run.endsWith !== null && run.endsWith >= addDays(thisWeek, -7);
  const volumes = [...groupBy(workouts, (workout) => localWeekStart(workout.day, calendar))]
    .map(([weekStart, own]) => ({ weekStart, volume: sumBy(own, (workout) => workout.volume) }))
    .filter((week) => week.volume > 0)
    .sort((a, b) => b.volume - a.volume || (a.weekStart < b.weekStart ? -1 : 1));
  const [best, second] = volumes;
  return [
    ...(best !== undefined &&
    second !== undefined &&
    volumes.length >= BEST_WEEK_OF &&
    best.weekStart >= period.from
      ? [{ kind: 'record_week' as const, ...best, previous: second.volume }]
      : []),
    ...(run.weeks >= RUN_WEEKS && run.endsWith !== null
      ? [{ kind: 'longest_run' as const, weeks: run.weeks, endsWith: run.endsWith, isRunning }]
      : []),
  ];
}

/** What stands out in the period, the news about lifts first. */
export function insights(input: InsightInput): Insight[] {
  return [
    ...strengthInsights(input.trends),
    ...recordInsight(input),
    ...stalledLifts(input).map((lift) => ({ kind: 'stalled' as const, ...lift })),
    ...muscleInsights(input),
    ...weekInsights(input),
  ];
}
