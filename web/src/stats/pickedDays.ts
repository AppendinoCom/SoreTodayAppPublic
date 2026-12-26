import type { DaySpan } from './period';

/**
 * The periods the muscles have beside those of every statistic, as the app's muscle volume does:
 * the running week, the one before and any days. Kept in the address in place of the period.
 */
export const PICKED_DAYS = 'days';

export type PickedDays = 'this' | 'last' | DaySpan;

const SPAN = /^(\d{4}-\d{2}-\d{2})\.\.(\d{4}-\d{2}-\d{2})$/;

export function parsePickedDays(value: string | null): PickedDays | null {
  if (value === 'this' || value === 'last') return value;
  const [, from, to] = SPAN.exec(value ?? '') ?? [];
  return from !== undefined && to !== undefined && from <= to ? { from, to } : null;
}

export const pickedDaysText = (days: PickedDays): string =>
  typeof days === 'string' ? days : `${days.from}..${days.to}`;

/** Only the pages of the muscles know such days; elsewhere the period stands. */
export function withPickedDays(path: string, days: string | null): string {
  if (days === null || !path.startsWith('/progress/muscles')) return path;
  return `${path}${path.includes('?') ? '&' : '?'}${PICKED_DAYS}=${days}`;
}

const DAY = 86_400_000;
/** Up to so many days are shown one by one. */
const BY_DAY = 14;

/** The query of the muscles over those days. */
export function pickedDaysQuery(days: PickedDays): Record<string, string | number | boolean> {
  if (days === 'this') return { weeks: 1, by: 'day' };
  if (days === 'last') return { weeks: 1, past: true, by: 'day' };
  const count = Math.round((Date.parse(days.to) - Date.parse(days.from)) / DAY) + 1;
  return { ...days, by: count <= BY_DAY ? 'day' : count > 366 ? 'month' : 'week' };
}
