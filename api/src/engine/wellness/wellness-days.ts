import type { ReadinessPlanView } from './readiness-plan.js';

/** A stored row of a collection with a row a day: its day, document and last write. */
export interface DayDocument {
  day: string;
  document: Record<string, unknown>;
  updatedAt: string;
}

/** One day as the API answers it: the signals, the device's score snapshot and the check-in. */
export interface WellnessDayView {
  day: string;
  /** What the health store said: the night and the day's signals; empty without them. */
  values: Record<string, unknown>;
  /** The snapshot the writing device computed; `null` without one. */
  scores: Record<string, unknown> | null;
  /** The lifter's morning check-in; `null` without one. */
  check_in: Record<string, unknown> | null;
  /** What the lifter answered to the day's Readiness offer; absent without an answer. */
  plan?: ReadinessPlanView;
  /** The latest write of the day's rows. */
  updated_at: string;
}

/** The day's Readiness answer as read from its settings row, with the row's last write. */
export interface DayPlan {
  day: string;
  plan: ReadinessPlanView;
  updatedAt: string;
}

function snapshotOf(document: Record<string, unknown>): Record<string, unknown> | null {
  const scores = document['scores'];
  return typeof scores === 'object' && scores !== null && !Array.isArray(scores)
    ? (scores as Record<string, unknown>)
    : null;
}

/**
 * Whether a stored day holds something from the health store. One without holds the phone's numbers
 * alone: of training, or of a check-in.
 */
export const hasWellnessData = (values: Record<string, unknown>): boolean =>
  Object.values(values).some((value) => value !== null && value !== undefined);

/**
 * `scores` with only the `kept` ones of its `details`, the blocks that say what the numbers are
 * made of; the numbers themselves and keys nobody knows stay.
 */
export function withDetails(
  scores: Record<string, unknown> | null,
  details: readonly string[],
  kept: readonly string[],
): Record<string, unknown> | null {
  if (scores === null) return null;
  return Object.fromEntries(
    Object.entries(scores).filter(([key]) => !details.includes(key) || kept.includes(key)),
  );
}

/**
 * The days that have a stored day or a check-in, newest first. Nothing is computed: the scores
 * are the snapshot the phone wrote, so the formulas live in the app only. An answer joins a day
 * that is there; it never makes a day on its own (an answer always follows a score).
 */
export function joinWellnessDays(
  days: readonly DayDocument[],
  checkIns: readonly DayDocument[],
  plans: readonly DayPlan[] = [],
): WellnessDayView[] {
  const byDay = new Map<string, WellnessDayView>();
  for (const { day, document, updatedAt } of days) {
    const values = Object.fromEntries(Object.entries(document).filter(([key]) => key !== 'scores'));
    byDay.set(day, {
      day,
      values,
      scores: snapshotOf(document),
      check_in: null,
      updated_at: updatedAt,
    });
  }
  for (const { day, document, updatedAt } of checkIns) {
    const found = byDay.get(day);
    if (found === undefined) {
      byDay.set(day, { day, values: {}, scores: null, check_in: document, updated_at: updatedAt });
    } else {
      found.check_in = document;
      if (updatedAt > found.updated_at) found.updated_at = updatedAt;
    }
  }
  for (const { day, plan, updatedAt } of plans) {
    const found = byDay.get(day);
    if (found === undefined) continue;
    found.plan = plan;
    if (updatedAt > found.updated_at) found.updated_at = updatedAt;
  }
  return [...byDay.values()].sort((a, b) => b.day.localeCompare(a.day));
}
