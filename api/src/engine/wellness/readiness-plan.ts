/**
 * The day's Readiness answer (docs/wellness/READINESS_PLAN.md §11.8, D8): the app keeps it in
 * the settings row `readinessPlan.<yyyy-mm-dd>`; the read API reports what the lifter chose.
 * The row also holds the morning's band and score: health data, never logged and never copied
 * here (the day's `scores` already carries them).
 */

/** Prefix of the day's answer row; the rest of the key is the calendar day. */
export const READINESS_PLAN_PREFIX = 'readinessPlan.';

export const READINESS_CHOICES = ['hold', 'lighter', 'asPlanned', 'move', 'rest'] as const;
export const READINESS_LEVELS = ['asPlanned', 'hold', 'lighter'] as const;

export type ReadinessChoice = (typeof READINESS_CHOICES)[number];
export type ReadinessLevel = (typeof READINESS_LEVELS)[number];

/** What the API says about the day's answer. */
export interface ReadinessPlanView {
  choice: ReadinessChoice;
  level: ReadinessLevel;
  /** True when the app applied the level on its own instead of the lifter picking it. */
  auto: boolean;
}

/** The settings key of `day`'s answer. */
export function readinessPlanKey(day: string): string {
  return `${READINESS_PLAN_PREFIX}${day}`;
}

/** The day a settings key names, or null when it is not an answer row. */
export function dayOfReadinessPlanKey(key: string): string | null {
  if (!key.startsWith(READINESS_PLAN_PREFIX)) return null;
  const day = key.slice(READINESS_PLAN_PREFIX.length);
  return /^\d{4}-\d{2}-\d{2}$/.test(day) ? day : null;
}

function isOneOf<T extends string>(values: readonly T[], value: unknown): value is T {
  return typeof value === 'string' && (values as readonly string[]).includes(value);
}

/**
 * The answer in a stored value, or null when the value is not one (a malformed row, or a choice
 * or level a newer app added): the day is then answered without `plan`, never with an error.
 */
export function readinessPlanOf(value: unknown): ReadinessPlanView | null {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return null;
  const { choice, level, auto } = value as Record<string, unknown>;
  if (!isOneOf(READINESS_CHOICES, choice) || !isOneOf(READINESS_LEVELS, level)) return null;
  return { choice, level, auto: auto === true };
}
