import type { WellnessDay } from '../api/types';
import { addDays, formatDay, formatMonthDay, parseDay } from '../lib/format';
import { spanText } from '../stats/period';
import type { TrendPoint } from '../ui/charts/TrendChart';
import {
  isWeekly,
  spanOf,
  type DayValue,
  type SpanValue,
  type Trend,
  type TrendMark,
} from './trends';
import { sleepMinutesOf } from './wellnessMath';
import { t } from '../text/text';

/** The values of the days for one line, of the days that have it. */
export const valuesOf = (
  days: readonly WellnessDay[],
  pick: (day: WellnessDay) => number | null | undefined,
): DayValue[] =>
  days.flatMap((day) => {
    const value = pick(day);
    return value == null ? [] : [{ day: day.day, value }];
  });

export const dayPath = (day: string): string => `/wellness?day=${day}`;

const WEEK = 7;

/** When a mark is of, and how many days its mean holds. */
function saying({ day, count }: TrendMark, weekly: boolean): { title: string; note?: string } {
  if (!weekly) return { title: formatDay(day) };
  return {
    title: spanText({ from: addDays(day, 1 - WEEK), to: day }),
    note:
      count === 1
        ? t('one day of the week')
        : t('{count, plural, one{average of {count} day} other{average of {count} days}}', {
            count,
          }),
  };
}

const opensDay = (day: string, weekly: boolean) => ({
  to: dayPath(day),
  text: weekly ? t('Opens {day}', { day: formatMonthDay(day) }) : t('Opens the day'),
});

/** The marks of a trend for a line; a click opens the day, or the last day of the week. */
export function linePoints({ marks }: Trend, days: number, note?: (day: string) => string | null) {
  const weekly = isWeekly(days);
  return marks.map((mark): TrendPoint => {
    const said = saying(mark, weekly);
    return {
      key: mark.day,
      time: parseDay(mark.day).getTime(),
      label: formatMonthDay(mark.day),
      title: said.title,
      values: [mark.value],
      note: said.note ?? note?.(mark.day) ?? undefined,
      opens: opensDay(mark.day, weekly),
    };
  });
}

/** A column for every day, or week, of the range; one without a mark is empty and says why. */
export function barPoints(
  { marks, from }: Trend,
  on: string,
  days: number,
  emptyOf: (day: string) => string,
) {
  const weekly = isWeekly(days);
  const last = weekly ? (marks[marks.length - 1]?.day ?? on) : on;
  const byDay = new Map(marks.map((mark) => [mark.day, mark]));
  const slots: string[] = [];
  for (let day = last; day >= from; day = addDays(day, weekly ? -WEEK : -1)) slots.unshift(day);
  return slots.map((day) => {
    const mark = byDay.get(day);
    const said = saying(mark ?? { day, value: 0, count: 0 }, weekly);
    return {
      key: day,
      label: formatMonthDay(day),
      title: said.title,
      values: [mark?.value ?? 0],
      note: mark ? said.note : emptyOf(day),
      opens: mark ? opensDay(day, weekly) : undefined,
    };
  });
}

/** "30-day average", "6-month average". */
export function averageName(span: SpanValue): string {
  const { days } = spanOf(span);
  return days > 90 ? t('6-month average') : t('{days}-day average', { days });
}

/** What to say in place of a line that needs a second day, `none` without a first one. */
export function missingLine({ marks, stats }: Trend, none: string): string | null {
  if (stats === null) return none;
  return marks.length < 2 ? t('The line starts with a second day') : null;
}

type Range = { low?: unknown; high?: unknown } | null | undefined;

const roundedOf = (range: Range) =>
  typeof range?.low === 'number' && typeof range.high === 'number'
    ? { low: Math.round(range.low), high: Math.round(range.high) }
    : null;

/** "normal 58–74". */
export function normalText(range: Range): string | null {
  const rounded = roundedOf(range);
  return rounded && t('normal {low}–{high}', rounded);
}

/** "normal 58–74 that day": what was normal on a day of a chart. */
export function normalThatDay(range: Range): string | null {
  const rounded = roundedOf(range);
  return rounded && t('normal {low}–{high} that day', rounded);
}

export interface NightTiming {
  day: string;
  /** Minutes after noon, so that a night is one stretch. */
  bed: number;
  wake: number;
  /** Minutes. */
  asleep: number | null;
  needed: number | null;
  /** From the check-in: the ends are of the time in bed. */
  isLogged: boolean;
}

const NOON = 12 * 60;
const DAY = 24 * 60;
const fromNoon = (minute: number) => (minute - NOON + DAY) % DAY;

/** A moment on the clock of this place, as the phone reads it. */
function minuteOf(moment: string): number {
  const at = new Date(moment);
  return at.getHours() * 60 + at.getMinutes();
}

/** The night the health store recorded, for a day the phone sent before it named its ends. */
function recordedNight(day: WellnessDay): NightTiming[] {
  const { sleep } = day.values;
  const asleep = sleepMinutesOf(day);
  const bed = sleep?.asleepFrom ?? sleep?.start;
  const wake = sleep?.asleepTo ?? sleep?.end;
  if (asleep === null || !bed || !wake) return [];
  return [
    {
      day: day.day,
      bed: fromNoon(minuteOf(bed)),
      wake: fromNoon(minuteOf(wake)),
      asleep,
      needed: day.scores?.sleepNeeded ?? null,
      isLogged: false,
    },
  ];
}

function nightOf(day: WellnessDay): NightTiming[] {
  const details = day.scores?.sleepDetails;
  if (details?.bedtime == null || details.wake == null) return recordedNight(day);
  return [
    {
      day: day.day,
      bed: fromNoon(details.bedtime),
      wake: fromNoon(details.wake),
      asleep: details.asleep ?? null,
      needed: details.needed ?? null,
      isLogged: details.logged === true,
    },
  ];
}

/** The nights of the range with both ends known, the oldest first. */
export const nightsOf = (days: readonly WellnessDay[], from: string): NightTiming[] =>
  days
    .filter(({ day }) => day >= from)
    .flatMap(nightOf)
    .sort((a, b) => a.day.localeCompare(b.day));

/** A minute after noon back on the clock. */
export const clockMinute = (afterNoon: number): number => (afterNoon + NOON) % DAY;
