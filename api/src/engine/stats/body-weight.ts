import { localWeekStart, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { addDays } from '../plan/week-plan.js';
import { groupBy, sumBy } from './log.js';
import { daysBetween, isWithin, type DaySpan, type StatsPeriod } from './period.js';

/**
 * Body weight over time. The rate and what is left to the goal are the app's (`weight_rate.dart`,
 * `body_weight.dart`), pinned by `fixtures/body-weight-rate.json`; the moving average and the
 * averages of weeks and months are the web's own.
 */

export interface WeighIn {
  day: string;
  kilograms: number;
}

export interface WeightRate {
  /** Change per week of the straight line through the weigh-ins of the last four weeks. */
  kilogramsPerWeek: number;
  weighIns: number;
  /** Days they span. */
  days: number;
}

/** Oldest first, one a day. */
export const byDay = <T extends { day: string }>(items: readonly T[]): T[] =>
  [...items].sort((a, b) => (a.day < b.day ? -1 : a.day > b.day ? 1 : 0));

const RATE_WEEKS = 4;
const RATE_MIN_WEIGH_INS = 3;
const RATE_MIN_DAYS = 10;

/**
 * How fast the weight moves; null with too few weigh-ins or over too few days: two a few days
 * apart say more about water than about the trend.
 */
export function weightRate(weighIns: readonly WeighIn[], today: string): WeightRate | null {
  const from = addDays(today, -7 * RATE_WEEKS);
  const points = byDay(weighIns).filter((w) => w.day >= from && w.day <= today);
  const first = points[0];
  const last = points.at(-1);
  if (first === undefined || last === undefined || points.length < RATE_MIN_WEIGH_INS) return null;
  const days = daysBetween(first.day, last.day);
  if (days < RATE_MIN_DAYS) return null;
  const xs = points.map((point) => daysBetween(first.day, point.day));
  const meanX = sumBy(xs, (x) => x) / xs.length;
  const meanY = sumBy(points, (point) => point.kilograms) / points.length;
  let numerator = 0;
  let denominator = 0;
  points.forEach((point, i) => {
    const dx = (xs[i] as number) - meanX;
    numerator += dx * (point.kilograms - meanY);
    denominator += dx * dx;
  });
  return { kilogramsPerWeek: (numerator / denominator) * 7, weighIns: points.length, days };
}

/** Under this many kilograms a week the rate is too slow to say when. */
const SLOWEST_RATE = 0.05;

/** Weeks from `latest` to `goal` at the rate; null when it does not move toward it. */
export function weeksToGoal(latest: number, goal: number, perWeek: number): number | null {
  const left = goal - latest;
  if (Math.abs(perWeek) < SLOWEST_RATE || left === 0) return null;
  return Math.sign(left) === Math.sign(perWeek) ? left / perWeek : null;
}

export type GoalDirection = 'toward' | 'away' | 'neutral';

/** Smaller changes than 50 g are no change. */
const CHANGE_TOLERANCE = 0.05;

/** Whether going from `before` to `after` moves toward the goal (the app's `trendOf`). */
export function goalDirection(before: number, after: number, goal: number | null): GoalDirection {
  if (goal === null || Math.abs(after - before) < CHANGE_TOLERANCE) return 'neutral';
  return Math.abs(after - goal) < Math.abs(before - goal) ? 'toward' : 'away';
}

/** Days the moving average looks back over, the day itself included. */
export const AVERAGE_DAYS = 7;

export interface WeightPoint extends WeighIn {
  /** The mean of the weigh-ins of the seven days up to it. */
  average: number;
}

/** Every weigh-in with the moving average up to it, oldest first. */
export function weightPoints<T extends WeighIn>(weighIns: readonly T[]): (T & WeightPoint)[] {
  const ordered = byDay(weighIns);
  return ordered.map((weighIn, i) => {
    const from = addDays(weighIn.day, 1 - AVERAGE_DAYS);
    const window = ordered.slice(0, i + 1).filter((other) => other.day >= from);
    return { ...weighIn, average: sumBy(window, (other) => other.kilograms) / window.length };
  });
}

export interface WeightChange {
  /** Kilograms, between the moving averages. */
  change: number;
  /** The weigh-in compared with. */
  since: string;
  direction: GoalDirection;
}

/**
 * The change of the moving average over the last `days` days: against the last weigh-in at least
 * that far before the latest one, but not more than half as far again. Null without such a one.
 */
export function changeOver(
  points: readonly WeightPoint[],
  days: number,
  goal: number | null,
): WeightChange | null {
  const latest = points.at(-1);
  if (latest === undefined) return null;
  const until = addDays(latest.day, -days);
  const from = addDays(latest.day, -Math.round(days * 1.5));
  const then = points.filter((point) => point.day <= until && point.day >= from).at(-1);
  if (then === undefined) return null;
  return {
    change: latest.average - then.average,
    since: then.day,
    direction: goalDirection(then.average, latest.average, goal),
  };
}

export interface WeightRange {
  weighIns: number;
  average: number;
  lowest: WeighIn;
  highest: WeighIn;
  /** From the first to the last weigh-in; null with one. */
  change: number | null;
}

/** The weigh-ins of a span; null without any. */
export function weightRange(points: readonly WeighIn[], span: DaySpan): WeightRange | null {
  const own = byDay(points.filter((point) => isWithin(point.day, span)));
  const first = own[0];
  const last = own.at(-1);
  if (first === undefined || last === undefined) return null;
  const pick = (isBetter: (a: number, b: number) => boolean): WeighIn => {
    const best = own.reduce((top, point) =>
      isBetter(point.kilograms, top.kilograms) ? point : top,
    );
    return { day: best.day, kilograms: best.kilograms };
  };
  return {
    weighIns: own.length,
    average: sumBy(own, (point) => point.kilograms) / own.length,
    lowest: pick((a, b) => a < b),
    highest: pick((a, b) => a > b),
    change: own.length < 2 ? null : last.kilograms - first.kilograms,
  };
}

export interface AveragedSpan extends DaySpan {
  weighIns: number;
  average: number;
  /** Against the last span before it that has a weigh-in. */
  change: number | null;
}

/** The average of every week or month (`spanOf` a day) with a weigh-in, oldest first. */
export function averagesBy(
  weighIns: readonly WeighIn[],
  spanOf: (day: string) => DaySpan,
): AveragedSpan[] {
  const spans = [...groupBy(byDay(weighIns), (point) => spanOf(point.day).from)];
  let before: number | null = null;
  return spans.map(([from, own]) => {
    const average = sumBy(own, (point) => point.kilograms) / own.length;
    const change = before === null ? null : average - before;
    before = average;
    return { from, to: spanOf(from).to, weighIns: own.length, average, change };
  });
}

export interface WeightTrendInput<T extends WeighIn> {
  /** The whole log, one weigh-in a day. */
  weighIns: readonly T[];
  goal: number | null;
  today: string;
  period: StatsPeriod;
  calendar: LifterCalendar;
}

/** Days a weekly and a monthly change look back; four weeks, so the same weekdays are compared. */
const WEEK_DAYS = 7;
const MONTH_DAYS = 28;

const weekOfDay = (calendar: LifterCalendar) => (day: string) => {
  const from = localWeekStart(day, calendar);
  return { from, to: addDays(from, 6) };
};

function monthOfDay(day: string): DaySpan {
  const from = `${day.slice(0, 7)}-01`;
  const end = new Date(`${from}T00:00:00Z`);
  end.setUTCMonth(end.getUTCMonth() + 1);
  return { from, to: addDays(end.toISOString().slice(0, 10), -1) };
}

/** What is left to the goal and when the present rate would reach it; null without a goal. */
function goalOf(latest: number | undefined, goal: number | null, rate: WeightRate | null) {
  if (goal === null || latest === undefined) return null;
  return {
    goal,
    left: goal - latest,
    weeks: rate === null ? null : weeksToGoal(latest, goal, rate.kilogramsPerWeek),
  };
}

/** Everything the page of the body weight shows, over `period` where it says so. */
export function weightTrend<T extends WeighIn>({
  weighIns,
  goal,
  today,
  period,
  calendar,
}: WeightTrendInput<T>) {
  const points = weightPoints(weighIns.filter((weighIn) => weighIn.day <= today));
  const own = points.filter((point) => isWithin(point.day, period));
  const [first] = points;
  const latest = points.at(-1);
  const rate = weightRate(points, today);
  return {
    latest: latest ?? null,
    points: own,
    weekChange: changeOver(points, WEEK_DAYS, goal),
    monthChange: changeOver(points, MONTH_DAYS, goal),
    rate,
    goal: goalOf(latest?.kilograms, goal, rate),
    range: weightRange(points, period),
    rangeBefore: period.before === null ? null : weightRange(points, period.before),
    rangeEver: first === undefined ? null : weightRange(points, { from: first.day, to: today }),
    weeks: averagesBy(own, weekOfDay(calendar)),
    months: averagesBy(own, monthOfDay),
  };
}
