import type { StatsPeriod } from '../api/types';
import { formatDay, formatMonthDay, parseDay, todayString } from '../lib/format';
import { countOfMonths, countOfWeeks } from '../text/counts';
import { locale, t, tc } from '../text/text';

/** A span of days, both ends included. */
export interface DaySpan {
  from: string;
  to: string;
}

/** The stretch of the log the pages of Progress and Body look at, kept in the address. */

export const PERIODS = ['4w', '12w', '6m', '1y', 'all'] as const;
export type Period = (typeof PERIODS)[number];

export const DEFAULT_PERIOD: Period = '12w';

/** Whole weeks the API is asked for; null for the whole log. */
const WEEKS: Record<Period, number | null> = { '4w': 4, '12w': 12, '6m': 26, '1y': 52, all: null };

const LONG: Record<Period, string> = {
  '4w': countOfWeeks(4),
  '12w': countOfWeeks(12),
  '6m': countOfMonths(6),
  '1y': t('Year'),
  all: tc('period', 'All'),
};
const SHORT: Record<Period, string> = {
  ...LONG,
  '4w': t('{count} wk', { count: 4 }),
  '12w': t('{count} wk', { count: 12 }),
  '6m': t('{count} mo', { count: 6 }),
};

export const periodOptions = (isShort: boolean) =>
  PERIODS.map((value) => ({ value, label: (isShort ? SHORT : LONG)[value] }));

export const parsePeriod = (value: string | null): Period =>
  PERIODS.find((period) => period === value) ?? DEFAULT_PERIOD;

/** The query of a statistic over `period`. */
export const periodQuery = (period: Period): { weeks?: number } => {
  const weeks = WEEKS[period];
  return weeks === null ? {} : { weeks };
};

/** `path` with the period carried along; the usual one is not written. */
export function withPeriod(path: string, period: Period): string {
  if (period === DEFAULT_PERIOD) return path;
  return `${path}${path.includes('?') ? '&' : '?'}period=${period}`;
}

const yearOf = (day: string) => parseDay(day).getFullYear();
const dayYearFormat = new Intl.DateTimeFormat(locale(), {
  month: 'short',
  day: 'numeric',
  year: 'numeric',
});
const formatDayYear = (day: string) => dayYearFormat.format(parseDay(day));

/** "Sep 29 – Dec 22", with the years once the stretch crosses one; a single day by its name. */
export function spanText({ from, to }: { from: string; to: string }): string {
  if (from === to) return formatDay(from);
  if (yearOf(from) === yearOf(to)) return `${formatMonthDay(from)} – ${formatMonthDay(to)}`;
  return `${formatDayYear(from)} – ${formatDayYear(to)}`;
}

/** The dates looked at and what they are compared with. */
export function periodText(period: StatsPeriod): string {
  const now = spanText(period);
  const { before } = period;
  if (before === null) return now;
  const dates = { now, before: spanText(before) };
  return before.is_partial
    ? t('{now} · before: {before}, where the log begins', dates)
    : t('{now} · before: {before}', dates);
}

/** The before a figure may be measured against: only one as long as the period itself. */
export const isComparable = (period: StatsPeriod): boolean =>
  period.before !== null && !period.before.is_partial;

/** The last day of a period that still runs; none for one that is over, whose last day is whole. */
export const openEnd = ({ to }: Pick<StatsPeriod, 'to'>): string => (to >= todayString() ? to : '');

const monthFormat = new Intl.DateTimeFormat(locale(), { month: 'short' });
const shortMonthYearFormat = new Intl.DateTimeFormat(locale(), {
  month: 'short',
  year: 'numeric',
});
const monthYearFormat = new Intl.DateTimeFormat(locale(), { month: 'long', year: 'numeric' });

const DAY = 86_400_000;
const daysBetween = (from: string, to: string) =>
  (parseDay(to).getTime() - parseDay(from).getTime()) / DAY;

/** Whether the stretches of a series are months: longer than a fortnight each. */
export function isMonthly(spans: readonly { from: string; to: string }[]): boolean {
  const [first, next] = spans;
  return first !== undefined && daysBetween(first.from, next?.from ?? first.to) > 14;
}

export type Stretch = 'day' | 'week' | 'month';

/** What a series is split by; a single stretch of one day is a day. */
export function stretchOf(spans: readonly { from: string; to: string }[]): Stretch {
  if (isMonthly(spans)) return 'month';
  return spans.length > 0 && spans.every(({ from, to }) => from === to) ? 'day' : 'week';
}

/** What a week or month is called under a chart and over its value. */
export function bucketNames(spans: readonly { from: string; to: string }[]) {
  const months = isMonthly(spans);
  return spans.map((span) => {
    if (months) {
      const date = parseDay(span.from);
      return {
        label: (date.getMonth() === 0 ? shortMonthYearFormat : monthFormat).format(date),
        title: monthYearFormat.format(date),
      };
    }
    return { label: formatMonthDay(span.from), title: spanText(span) };
  });
}
