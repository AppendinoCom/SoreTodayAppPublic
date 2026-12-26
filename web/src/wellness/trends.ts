import { addDays } from '../lib/format';
import { countOfDays, countOfMonths } from '../text/counts';

/**
 * The marks and figures of the trend charts over the numbers the phone sent, by the rules of the
 * app (wellness_trends.dart, biomarker_trend.dart); held to it by `fixtures/wellness-trends.json`.
 */

export const SPANS = [
  { value: '7', label: countOfDays(7), days: 7 },
  { value: '30', label: countOfDays(30), days: 30 },
  { value: '90', label: countOfDays(90), days: 90 },
  { value: '182', label: countOfMonths(6), days: 182 },
] as const;

export type SpanValue = (typeof SPANS)[number]['value'];

export const spanOf = (value: string | null) =>
  SPANS.find((span) => span.value === value) ?? SPANS[1];

/** Ranges up to this many days have a mark a day, longer ones a mark a week. */
const DAILY_UP_TO = 30;
const WEEK = 7;
/** Nights the spread of bedtimes needs. */
const SPREAD_NIGHTS = 3;

export const isWeekly = (days: number): boolean => days > DAILY_UP_TO;

export interface DayValue {
  day: string;
  value: number;
}

export interface TrendMark extends DayValue {
  /** The values it is the mean of; 1 for a day. */
  count: number;
}

export interface TrendStats {
  latest: number;
  average: number;
  lowest: number;
  highest: number;
  days: number;
}

export const mean = (values: readonly number[]): number =>
  values.reduce((sum, value) => sum + value, 0) / values.length;

/** One mark a week, counted back from the latest day; a week without values has none. */
function weekly(shown: readonly DayValue[], from: string): TrendMark[] {
  const last = shown[shown.length - 1];
  const marks: TrendMark[] = [];
  for (let end = last?.day ?? ''; end !== '' && end >= from; end = addDays(end, -WEEK)) {
    const start = addDays(end, 1 - WEEK);
    const week = shown.filter(({ day }) => day >= start && day <= end);
    if (week.length > 0) {
      marks.unshift({ day: end, value: mean(week.map(({ value }) => value)), count: week.length });
    }
  }
  return marks;
}

export interface Trend {
  from: string;
  marks: TrendMark[];
  /** Of the single days, also when the marks are weeks; `null` without a value in the range. */
  stats: TrendStats | null;
}

/** The marks and figures of `values` over the `days` that end on `on`. */
export function trendOf(values: readonly DayValue[], on: string, days: number): Trend {
  const from = addDays(on, 1 - days);
  const shown = values
    .filter(({ day }) => day >= from && day <= on)
    .sort((a, b) => a.day.localeCompare(b.day));
  const all = shown.map(({ value }) => value);
  return {
    from,
    marks: isWeekly(days) ? weekly(shown, from) : shown.map((mark) => ({ ...mark, count: 1 })),
    stats:
      all.length === 0
        ? null
        : {
            latest: all[all.length - 1] ?? 0,
            average: mean(all),
            lowest: Math.min(...all),
            highest: Math.max(...all),
            days: all.length,
          },
  };
}

const DAY = 24 * 60;

/** The mean of clock times on the clock face; `null` when they cancel out. */
function meanClock(times: readonly number[]): number | null {
  const angles = times.map((minute) => (2 * Math.PI * minute) / DAY);
  const x = angles.reduce((sum, angle) => sum + Math.cos(angle), 0);
  const y = angles.reduce((sum, angle) => sum + Math.sin(angle), 0);
  if (Math.abs(x) < 1e-9 && Math.abs(y) < 1e-9) return null;
  return (Math.round((Math.atan2(y, x) / (2 * Math.PI)) * DAY) + DAY) % DAY;
}

/** How far clock times stray from their mean, the mean distance in minutes. */
export function clockSpread(times: readonly number[]): number | null {
  if (times.length < SPREAD_NIGHTS) return null;
  const usual = meanClock(times);
  if (usual === null) return null;
  const away = times.map((minute) => {
    const apart = Math.abs(minute - usual) % DAY;
    return Math.min(apart, DAY - apart);
  });
  return Math.round(mean(away));
}
