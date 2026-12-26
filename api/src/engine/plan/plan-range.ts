import { addDays, weekStart } from './week-plan.js';

/** The most days one read of the weekly plan covers, both ends counted. */
export const MAX_PLAN_RANGE_DAYS = 62;

export interface PlanRange {
  from: string;
  to: string;
}

export type PlanRangeAnswer =
  | { ok: true; range: PlanRange }
  | { ok: false; code: 'range_incomplete' | 'range_reversed' | 'range_too_long' };

/** Whole days from `from` to `to`, both counted. */
function daysIn({ from, to }: PlanRange): number {
  const start = Date.parse(`${from}T00:00:00Z`);
  const end = Date.parse(`${to}T00:00:00Z`);
  return Math.round((end - start) / 86_400_000) + 1;
}

/**
 * The days a read of the weekly plan covers: `from` to `to` when both are given, else the week
 * (Monday to Sunday) of `day`. Days are `2026-12-09`.
 */
export function planRange(query: {
  from?: string | undefined;
  to?: string | undefined;
  day: string;
}): PlanRangeAnswer {
  const { from, to } = query;
  if (from === undefined && to === undefined) {
    const monday = weekStart(query.day);
    return { ok: true, range: { from: monday, to: addDays(monday, 6) } };
  }
  if (from === undefined || to === undefined) return { ok: false, code: 'range_incomplete' };
  if (from > to) return { ok: false, code: 'range_reversed' };
  if (daysIn({ from, to }) > MAX_PLAN_RANGE_DAYS) return { ok: false, code: 'range_too_long' };
  return { ok: true, range: { from, to } };
}
