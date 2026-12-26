import { READINESS_PLAN_PREFIX } from '../wellness/readiness-plan.js';

/**
 * What a coach acting for a client never receives from a training endpoint (ADR 0001, point 7):
 * the health-derived parts. The health tables themselves are closed to a coach in the database;
 * these cover the health values kept on training rows and in the settings.
 */

/** A workout without its Readiness mark, which carries the morning's band and score. */
export function withoutReadiness<T extends { readiness: unknown }>(workout: T): T {
  return { ...workout, readiness: null };
}

/** The settings without the `readinessPlan.<day>` rows, which keep the day's band and score. */
export function withoutHealthSettings<T extends { key: string }>(settings: readonly T[]): T[] {
  return settings.filter((setting) => !setting.key.startsWith(READINESS_PLAN_PREFIX));
}
