import { localWeekStart, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { addDays } from '../plan/week-plan.js';

/**
 * The stretch of time the statistics look at: whole weeks of the lifter's calendar, the running one
 * up to today. The stretch before it is as long to the day, so a week half over is compared with
 * the same half of a week.
 */

/** A span of the lifter's days, both ends included. */
export interface DaySpan {
  from: string;
  to: string;
}

export interface EarlierSpan extends DaySpan {
  weeks: number;
  /** The log begins inside it: what it says is less than a whole period. */
  isPartial: boolean;
}

export interface StatsPeriod extends DaySpan {
  /** Calendar days in it. */
  days: number;
  /**
   * Weeks the per-week figures divide by: the weeks it touches, the running one whole (as the
   * app's `VolumePeriod` of the last four weeks). Of picked days one for a week or less, else what
   * the days come to.
   */
  weeks: number;
  /** As many days right before it; null when the log says too little about them. */
  before: EarlierSpan | null;
}

/** The whole weeks of a period: the running one is left out; null when there is no other. */
export function wholeWeeksOf(
  period: DaySpan,
  calendar: LifterCalendar,
  today = period.to,
): (DaySpan & { weeks: number }) | null {
  const end = period.to < today ? addDays(period.to, 1) : period.to;
  const to = addDays(localWeekStart(end, calendar), -1);
  const first = localWeekStart(period.from, calendar);
  const from = first === period.from ? first : addDays(first, 7);
  return to < from ? null : { from, to, weeks: weeksBetween(from, localWeekStart(to, calendar)) };
}

export type Bucket = 'day' | 'week' | 'month';

export const daysBetween = (from: string, to: string): number =>
  Math.round((Date.parse(`${to}T00:00:00Z`) - Date.parse(`${from}T00:00:00Z`)) / 86_400_000);

/** The lifter's weeks from the one that begins on `first` to the one that begins on `last`. */
const weeksBetween = (first: string, last: string): number => daysBetween(first, last) / 7 + 1;

export const isWithin = (day: string, span: DaySpan): boolean => day >= span.from && day <= span.to;

/**
 * The `weeks` weeks before `period`, up to the same day of the week as today, when the log covers
 * at least half of them: against less, everything would look like growth.
 */
function earlierOf(
  period: DaySpan,
  weeks: number,
  firstDay: string,
  firstWeek: string,
): EarlierSpan | null {
  const from = addDays(period.from, -7 * weeks);
  const to = addDays(period.to, -7 * weeks);
  if (daysBetween(from, firstDay) > daysBetween(from, to) / 2) return null;
  const covered = firstWeek > from ? firstWeek : from;
  return {
    from: covered,
    to,
    weeks: weeksBetween(covered, addDays(period.from, -7)),
    isPartial: firstDay > addDays(from, 6),
  };
}

/**
 * The last `weeks` weeks up to `today`, or with null all of them. It never reaches before the week
 * the log began in (`firstDay`; null for an empty one): weeks before the first workout are not
 * weeks without training.
 */
export function periodOf(
  weeks: number | null,
  today: string,
  firstDay: string | null,
  calendar: LifterCalendar,
): StatsPeriod {
  const thisWeek = localWeekStart(today, calendar);
  const firstWeek =
    firstDay === null || firstDay > today ? thisWeek : localWeekStart(firstDay, calendar);
  const asked = weeks === null ? firstWeek : addDays(thisWeek, -7 * (weeks - 1));
  const from = asked < firstWeek ? firstWeek : asked;
  return {
    from,
    to: today,
    days: daysBetween(from, today) + 1,
    weeks: weeksBetween(from, thisWeek),
    before:
      weeks === null || firstDay === null || from !== asked
        ? null
        : earlierOf({ from, to: today }, weeks, firstDay, firstWeek),
  };
}

/** Weeks picked days count as (the app's `VolumePeriod.weeks`). */
const weeksOfDays = (days: number): number => (days <= 7 ? 1 : days / 7);

/**
 * The days a lifter picked, up to `today`, against as many days right before them when the log
 * covers at least half of those.
 */
export function periodOfDays(span: DaySpan, today: string, firstDay: string | null): StatsPeriod {
  const from = span.from > today ? today : span.from;
  const to = span.to > today ? today : span.to;
  const days = daysBetween(from, to) + 1;
  const weeks = weeksOfDays(days);
  const start = addDays(from, -days);
  const isCovered = firstDay !== null && daysBetween(start, firstDay) <= days / 2;
  const isPartial = firstDay !== null && firstDay > start;
  return {
    ...{ from, to, days, weeks },
    before: isCovered ? { from: start, to: addDays(from, -1), weeks, isPartial } : null,
  };
}

/** The last `weeks` weeks that are over: the running one is not among them. */
export function pastWeeks(weeks: number, today: string, calendar: LifterCalendar): DaySpan {
  const thisWeek = localWeekStart(today, calendar);
  return { from: addDays(thisWeek, -7 * weeks), to: addDays(thisWeek, -1) };
}

const monthStart = (day: string): string => `${day.slice(0, 7)}-01`;

function nextMonth(day: string): string {
  const date = new Date(`${monthStart(day)}T00:00:00Z`);
  date.setUTCMonth(date.getUTCMonth() + 1);
  return date.toISOString().slice(0, 10);
}

const startOf = (day: string, by: Bucket, calendar: LifterCalendar): string => {
  if (by === 'day') return day;
  return by === 'week' ? localWeekStart(day, calendar) : monthStart(day);
};

/** The days, weeks or months a span touches, oldest first, cut to the span at both ends. */
export function bucketsOf(span: DaySpan, by: Bucket, calendar: LifterCalendar): DaySpan[] {
  const buckets: DaySpan[] = [];
  let start = startOf(span.from, by, calendar);
  while (start <= span.to) {
    const next = by === 'month' ? nextMonth(start) : addDays(start, by === 'week' ? 7 : 1);
    const last = addDays(next, -1);
    buckets.push({
      from: start < span.from ? span.from : start,
      to: last > span.to ? span.to : last,
    });
    start = next;
  }
  return buckets;
}

/** The items of each bucket by their day; a day outside every bucket is left out. */
export function inBuckets<T>(
  items: readonly T[],
  dayOf: (item: T) => string,
  buckets: readonly DaySpan[],
): T[][] {
  const filled: T[][] = buckets.map(() => []);
  for (const item of items) {
    const day = dayOf(item);
    let low = 0;
    let high = buckets.length - 1;
    while (low < high) {
      const mid = Math.ceil((low + high) / 2);
      if ((buckets[mid] as DaySpan).from <= day) low = mid;
      else high = mid - 1;
    }
    const bucket = buckets[low];
    if (bucket !== undefined && isWithin(day, bucket)) filled[low]?.push(item);
  }
  return filled;
}
