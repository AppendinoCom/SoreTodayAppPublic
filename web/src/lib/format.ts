import { locale, t } from '../text/text';

/** Parses a calendar day (`2026-12-05`) as a local date, not midnight UTC. */
export function parseDay(day: string): Date {
  const [year, month, date] = day.split('-').map(Number);
  return new Date(year ?? 1970, (month ?? 1) - 1, date ?? 1);
}

/** Local calendar day of a date as `YYYY-MM-DD`. */
export function dayString(date: Date): string {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

export function todayString(): string {
  return dayString(new Date());
}

export function addDays(day: string, days: number): string {
  const date = parseDay(day);
  date.setDate(date.getDate() + days);
  return dayString(date);
}

/** Monday of the week a day belongs to (weeks run Monday to Sunday, as in the app). */
export function startOfWeek(day: string): string {
  const date = parseDay(day);
  const weekday = (date.getDay() + 6) % 7;
  return addDays(day, -weekday);
}

export function weekDays(startMonday: string): string[] {
  return Array.from({ length: 7 }, (_, index) => addDays(startMonday, index));
}

// Dates read as in the app (`DateFormat` with the English locale): "Sun, Dec 20",
// "Sunday, December 20", "Fri, Dec 18, 2026 · 17:30", with a 24-hour clock.
const dayFormat = new Intl.DateTimeFormat(locale(), {
  weekday: 'short',
  month: 'short',
  day: 'numeric',
});
const longDayFormat = new Intl.DateTimeFormat(locale(), {
  weekday: 'long',
  month: 'long',
  day: 'numeric',
});
const dateFormat = new Intl.DateTimeFormat(locale(), {
  weekday: 'short',
  month: 'short',
  day: 'numeric',
  year: 'numeric',
});
const timeFormat = new Intl.DateTimeFormat(locale(), {
  hour: '2-digit',
  minute: '2-digit',
  hourCycle: 'h23',
});

const monthDayFormat = new Intl.DateTimeFormat(locale(), { month: 'short', day: 'numeric' });

export const formatDay = (day: string): string => dayFormat.format(parseDay(day));
/** "Fri, Dec 18", "Thu, Dec 18, 2025": a day that may be of another year, which it then says. */
export const formatPastDay = (day: string, today = todayString()): string =>
  day.slice(0, 4) === today.slice(0, 4) ? formatDay(day) : dateFormat.format(parseDay(day));
/** "Dec 14": chart axes and week starts. */
export const formatMonthDay = (day: string): string => monthDayFormat.format(parseDay(day));
const weekdayFormat = new Intl.DateTimeFormat(locale(), { weekday: 'short' });
/** "Tue": the head of a day in a week. */
export const formatShortWeekday = (day: string): string => weekdayFormat.format(parseDay(day));
const longWeekdayFormat = new Intl.DateTimeFormat(locale(), { weekday: 'long' });
/** "Tuesday": a day of the week shown, in a sentence. */
export const formatWeekday = (day: string): string => longWeekdayFormat.format(parseDay(day));
export const formatLongDay = (day: string): string => longDayFormat.format(parseDay(day));
export const formatDateTime = (iso: string | null | undefined): string =>
  iso ? `${dateFormat.format(new Date(iso))} · ${timeFormat.format(new Date(iso))}` : '—';
const yearDayFormat = new Intl.DateTimeFormat(locale(), {
  month: 'short',
  day: 'numeric',
  year: 'numeric',
});
/** "Dec 18, 2026": the day since which something holds. */
export const formatSince = (iso: string): string => yearDayFormat.format(new Date(iso));
export const formatTime = (iso: string): string => timeFormat.format(new Date(iso));

/** Local value for datetime-local inputs from an ISO instant. */
export function toLocalInput(iso: string | null | undefined): string {
  if (!iso) return '';
  const date = new Date(iso);
  const pad = (value: number) => String(value).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(
    date.getHours(),
  )}:${pad(date.getMinutes())}`;
}

export function fromLocalInput(value: string): string {
  return new Date(value).toISOString();
}

export function formatDuration(startIso: string, endIso: string | null): string {
  if (!endIso) return t('in progress');
  const minutes = Math.max(0, Math.floor((Date.parse(endIso) - Date.parse(startIso)) / 60000));
  if (minutes < 60) return t('{minutes} min', { minutes });
  const hours = Math.floor(minutes / 60);
  const rest = minutes % 60;
  return rest === 0
    ? t('{hours} h', { hours })
    : t('{hours} h {minutes} min', { hours, minutes: rest });
}

/** At most `digits` decimals; what rounds to nothing has no sign, never "-0". */
export function formatNumber(value: number, digits = 1): string {
  return new Intl.NumberFormat(locale(), {
    maximumFractionDigits: digits,
    signDisplay: 'negative',
  }).format(value);
}

/** Always `digits` decimals: `5.00`. */
export const formatFixed = (value: number, digits: number): string =>
  new Intl.NumberFormat(locale(), {
    minimumFractionDigits: digits,
    maximumFractionDigits: digits,
    useGrouping: false,
  }).format(value);

export function formatKg(value: number): string {
  return t('{weight} kg', { weight: formatNumber(value, 2) });
}

export function formatMinutes(minutes: number): string {
  if (minutes < 60) return t('{minutes} min', { minutes });
  const hours = Math.floor(minutes / 60);
  const rest = minutes % 60;
  return rest === 0
    ? t('{hours} h', { hours })
    : t('{hours} h {minutes} min', { hours, minutes: rest });
}

/** The name of a copy, as the app names it. */
export const copyName = (name: string): string => t('{name} (copy)', { name });

/** Short date and time from an ISO instant, used in lists and sync overview. */
export function formatUpdated(iso: string | null): string {
  if (!iso) return t('Never');
  return formatDateTime(iso);
}

/** A workout's length in whole minutes; one shorter than a minute counts as one, as in the app. */
export const wholeMinutes = (seconds: number): number => Math.max(1, Math.floor(seconds / 60));

/** Whole minutes, as the app shows a workout's length ("49 min", "1 h 05 min"). */
export function minutesLabel(seconds: number | null): string | null {
  if (seconds === null) return null;
  const minutes = wholeMinutes(seconds);
  if (minutes < 60) return t('{minutes} min', { minutes });
  return t('{hours} h {minutes} min', {
    hours: Math.floor(minutes / 60),
    minutes: String(minutes % 60).padStart(2, '0'),
  });
}

/** A time as a clock: `45:10`, `1:05:00`. */
export function formatClock(totalSeconds: number): string {
  const whole = Math.round(totalSeconds);
  const hours = Math.floor(whole / 3600);
  const minutes = Math.floor((whole % 3600) / 60);
  const seconds = String(whole % 60).padStart(2, '0');
  return hours > 0
    ? `${hours}:${String(minutes).padStart(2, '0')}:${seconds}`
    : `${minutes}:${seconds}`;
}

/** A pace in seconds per kilometre as the app shows it: `5:12 /km`. */
export const formatPace = (secondsPerKm: number): string =>
  t('{time} /km', { time: formatClock(secondsPerKm) });

/** A distance: metres under a kilometre, else kilometres. */
export const formatMeters = (meters: number): string =>
  meters < 1000
    ? t('{meters} m', { meters: Math.round(meters) })
    : t('{kilometers} km', { kilometers: formatFixed(meters / 1000, 2) });

/** Training days that may differ by week, as the API gives them. */
export interface DayRange {
  fewest: number;
  most: number;
}

/** "4", or "3–6" where the weeks differ. */
export const formatDayRange = ({ fewest, most }: DayRange): string =>
  fewest === most ? `${fewest}` : `${fewest}–${most}`;

/** "1 day a week", "3–6 days a week". */
export const formatDaysAWeek = (days: DayRange): string =>
  t('{most, plural, one{{days} day a week} other{{days} days a week}}', {
    days: formatDayRange(days),
    most: days.most,
  });
