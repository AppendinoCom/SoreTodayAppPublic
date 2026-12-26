import type { LiveExercise } from '../api/types';

/** The last working set of an exercise against the same day a week earlier. */
export interface WeeklyProgress {
  week: number;
  /** Kilograms. */
  before: number;
  now: number;
  /** To one decimal. */
  percent: number;
  /** What this week is; an intro or a deload week is no step back. */
  kind: 'normal' | 'intro' | 'deload';
}

/** Rounded away from zero in the middle, as the app rounds. */
const rounded = (value: number): number => Math.sign(value) * Math.round(Math.abs(value));

/**
 * Said once the last planned working set is logged with a weight (the app's `weeklyProgressOf`;
 * fixtures/weekly-progress.json); null when there is nothing to hold it against.
 */
export function weeklyProgressOf({
  lines,
  week_before: before,
}: Pick<LiveExercise, 'lines' | 'week_before'>): WeeklyProgress | null {
  const last = lines
    .filter((line) => line.type === 'working' && line.planned !== null && !line.extra)
    .at(-1);
  const now = last?.logged?.weight ?? 0;
  if (before === null || now <= 0) return null;
  return {
    ...{ week: before.week, before: before.weight, now, kind: before.this_week },
    percent: rounded(((now - before.weight) / before.weight) * 1000) / 10,
  };
}
