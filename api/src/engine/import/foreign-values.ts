import type { TimeZone, WallTime } from '../calendar/time-zone.js';
import type { ForeignWeightUnit } from './foreign-history.js';

/**
 * The cells of another app's export as values of this app
 * (`app/lib/domain/import/foreign_values.dart`).
 */

/** Kilograms in a pound, exactly. */
export const KILOGRAMS_PER_POUND = 0.45359237;

const NUMBER = /^[+-]?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?$/i;

/** A number: `82.5`, `82,5`, ` 100 `; null for an empty cell or anything that is no number. */
export function numberOf(cell: string): number | null {
  const text = cell.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (!NUMBER.test(text)) return null;
  const value = Number(text);
  return Number.isFinite(value) ? value : null;
}

/** A number above nothing. */
function amountOf(cell: string): number | null {
  const value = numberOf(cell);
  return value === null || value <= 0 ? null : value;
}

/** A whole number of repetitions or seconds; null for none or zero. */
export function countOf(cell: string): number | null {
  const value = amountOf(cell);
  return value === null ? null : Math.round(value);
}

/** A weight in kilograms, to the gram; null for none or zero. */
export function kilogramsOf(cell: string, unit: ForeignWeightUnit): number | null {
  const value = amountOf(cell);
  if (value === null) return null;
  return Math.round((unit === 'lb' ? value * KILOGRAMS_PER_POUND : value) * 1000) / 1000;
}

/** The unit a cell like `kgs`, `lbs` or `Weight (lbs)` names, if any. */
export function weightUnitOf(text: string): ForeignWeightUnit | null {
  if (/\b(lb|lbs|pounds?)\b/i.test(text)) return 'lb';
  if (/\b(kg|kgs|kilos?|kilograms?)\b/i.test(text)) return 'kg';
  return null;
}

const METERS_PER: ReadonlyMap<string, number> = new Map([
  ...(['m', 'meter', 'meters', 'metres'] as const).map((unit) => [unit, 1] as const),
  ...(['km', 'kms', 'kilometers', 'kilometres'] as const).map((unit) => [unit, 1000] as const),
  ...(['mi', 'mile', 'miles'] as const).map((unit) => [unit, 1609.344] as const),
  ...(['ft', 'feet'] as const).map((unit) => [unit, 0.3048] as const),
  ...(['yd', 'yds', 'yards'] as const).map((unit) => [unit, 0.9144] as const),
  ['cm', 0.01] as const,
]);

/** A distance in meters; null for none, zero or a unit this app does not know. */
export function metersOf(cell: string, unit: string): number | null {
  const value = amountOf(cell);
  const per = METERS_PER.get(unit.trim().toLowerCase());
  return value === null || per === undefined ? null : Math.round(value * per * 10) / 10;
}

function secondsIn(text: string): number | null {
  if (text.includes(':')) {
    const parts = text.split(':').map((part) => (/^[+-]?\d+$/.test(part.trim()) ? +part : null));
    if (parts.length > 3 || parts.includes(null)) return null;
    return parts.reduce<number>((total, part) => total * 60 + (part ?? 0), 0);
  }
  if (/[hms]/.test(text)) {
    const unit = (letter: string) =>
      Number(new RegExp(`(\\d+)\\s*${letter}`).exec(text)?.[1] ?? '0');
    return unit('h') * 3600 + unit('m') * 60 + unit('s');
  }
  const value = numberOf(text);
  return value === null ? null : Math.round(value);
}

/** A span of time in seconds: `90`, `1:30`, `0:01:30`, `1h 5m`, `45m`, `30s`; null for zero. */
export function secondsOf(cell: string): number | null {
  const seconds = secondsIn(cell.trim().toLowerCase());
  return seconds === null || seconds <= 0 ? null : seconds;
}

/**
 * An effort rating; null for an empty cell or a value off the scale. RPE has no zero, so a zero
 * there means "not rated"; RIR 0 is a set taken to failure and is kept.
 */
export function effortOf(cell: string, zeroIsRating: boolean): number | null {
  const value = numberOf(cell);
  if (value === null || value < 0 || value > 10) return null;
  return value === 0 && !zeroIsRating ? null : value;
}

/** A cell's text; null when it is empty. */
export const textOf = (cell: string): string | null => cell.trim() || null;

const MONTHS = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];

const ISO_DATE = /^(\d{4})-(\d{1,2})-(\d{1,2})(?: (\d{1,2}):(\d{2})(?::(\d{2}))?)?/;
const DAY_FIRST = /^(\d{1,2})\s+([a-z]{3})[a-z]*\.?\s+(\d{4})(?:,?\s+(\d{1,2}):(\d{2}))?/;
const MONTH_FIRST = /^([a-z]{3})[a-z]*\.?\s+(\d{1,2}),?\s+(\d{4})(?:,?\s+(\d{1,2}):(\d{2}))?/;
const WITH_ZONE = /^(\d{4}-\d{2}-\d{2})[t ](\d{2}:\d{2}.*?) ?(z|[+-]\d{2}:?\d{2})$/;

type Part = string | undefined;

/** Year, month, day and time of a cell in any of the shapes; undefined for none of them. */
function partsOf(text: string): readonly Part[] | undefined {
  const iso = ISO_DATE.exec(text);
  if (iso) return iso.slice(1);
  const dayFirst = DAY_FIRST.exec(text);
  if (dayFirst) {
    const [, day, month = '', year, ...time] = dayFirst;
    return [year, String(MONTHS.indexOf(month) + 1), day, ...time];
  }
  const monthFirst = MONTH_FIRST.exec(text);
  if (monthFirst) {
    const [, month = '', day, year, ...time] = monthFirst;
    return [year, String(MONTHS.indexOf(month) + 1), day, ...time];
  }
  return undefined;
}

function wallTimeOf(parts: readonly Part[]): WallTime | null {
  const [year = 0, month = 0, day = 0, hour = 12, minute = 0, second = 0] = parts.map((part) =>
    part === undefined ? undefined : Number(part),
  );
  const isDay = year >= 1 && month >= 1 && month <= 12 && day >= 1 && day <= 31;
  return isDay ? [year, month - 1, day, hour, minute, second] : null;
}

/**
 * Moments as these apps write them, on the clock of the phone they were logged on:
 * `2024-03-07 18:20:05`, `2024-03-07`, `7 Mar 2024, 18:20`, `Mar 7, 2024, 18:20`. A moment written
 * with a zone (`…T18:20:05Z`, `… 18:20:05 +0000`) is taken in that zone. A day without a time is put at noon, so no
 * time zone moves it to another day.
 */
export class MomentReader {
  /** Every row of a workout has the same start; it is read once. */
  private readonly known = new Map<string, number | null>();

  constructor(private readonly zone: Pick<TimeZone, 'momentOf'>) {}

  /** Milliseconds since the epoch, or null for a cell that is no moment. */
  read(cell: string): number | null {
    const known = this.known.get(cell);
    if (known !== undefined) return known;
    const moment = this.parse(cell.trim().toLowerCase());
    this.known.set(cell, moment);
    return moment;
  }

  private parse(text: string): number | null {
    const zoned = WITH_ZONE.exec(text);
    if (zoned) {
      const [, day, time, zone = ''] = zoned;
      const offset = zone === 'z' ? 'Z' : `${zone.slice(0, 3)}:${zone.slice(-2)}`;
      const moment = Date.parse(`${day}T${time}${offset}`);
      return Number.isNaN(moment) ? null : moment;
    }
    const wall = wallTimeOf(partsOf(text) ?? []);
    return wall && this.zone.momentOf(wall);
  }
}
