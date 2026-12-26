import { addDays } from '../plan/week-plan.js';

/**
 * The most days one read of wellness days covers, both ends counted (docs/WELLNESS.md 1.7): six
 * months, the longest range the trends show.
 */
export const MAX_WELLNESS_RANGE_DAYS = 186;

/** Days read when neither a day nor a range is given: the week that ends today. */
export const DEFAULT_WELLNESS_DAYS = 7;

export interface WellnessRange {
  from: string;
  to: string;
}

export type WellnessRangeAnswer =
  | { ok: true; range: WellnessRange }
  | { ok: false; code: 'range_incomplete' | 'range_reversed' | 'range_too_long' };

/** Whole days from `from` to `to`, both counted. */
function daysIn({ from, to }: WellnessRange): number {
  const start = Date.parse(`${from}T00:00:00Z`);
  const end = Date.parse(`${to}T00:00:00Z`);
  return Math.round((end - start) / 86_400_000) + 1;
}

/**
 * The days a read of wellness covers: `from` to `to` when both are given, else the one `day`,
 * else the {@link DEFAULT_WELLNESS_DAYS} days that end on `today`. Days are `2026-12-13`.
 */
export function wellnessRange(query: {
  from?: string | undefined;
  to?: string | undefined;
  day?: string | undefined;
  today: string;
}): WellnessRangeAnswer {
  const { from, to, day } = query;
  if (from === undefined && to === undefined) {
    if (day !== undefined) return { ok: true, range: { from: day, to: day } };
    const last = query.today;
    return { ok: true, range: { from: addDays(last, 1 - DEFAULT_WELLNESS_DAYS), to: last } };
  }
  if (from === undefined || to === undefined) return { ok: false, code: 'range_incomplete' };
  if (from > to) return { ok: false, code: 'range_reversed' };
  if (daysIn({ from, to }) > MAX_WELLNESS_RANGE_DAYS) return { ok: false, code: 'range_too_long' };
  return { ok: true, range: { from, to } };
}
