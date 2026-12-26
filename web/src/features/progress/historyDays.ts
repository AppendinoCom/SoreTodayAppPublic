import { addDays } from '../../lib/format';
import { shiftMonth } from '../../lib/monthGrid';
import type { DaySpan } from '../../stats/opens';

const DAY = /^\d{4}-\d{2}-\d{2}$/;

/** The days the history is narrowed to by its address; null for all of it. */
export function parseDays(params: URLSearchParams): DaySpan | null {
  const from = params.get('from') ?? '';
  const to = params.get('to') ?? '';
  return DAY.test(from) && DAY.test(to) && from <= to ? { from, to } : null;
}

/** The same address without them. */
export function withoutDays(params: URLSearchParams): URLSearchParams {
  const all = new URLSearchParams(params);
  all.delete('from');
  all.delete('to');
  return all;
}

/** The same address narrowed to them. */
export function withDays(params: URLSearchParams, { from, to }: DaySpan): URLSearchParams {
  const some = new URLSearchParams(params);
  some.set('from', from);
  some.set('to', to);
  return some;
}

/** All days of the month that begins on `month`. */
export const monthSpan = (month: string): DaySpan => ({
  from: month,
  to: addDays(shiftMonth(month, 1), -1),
});
