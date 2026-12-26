import type { MuscleRow, MusclesOverTime } from '../api/types';

type Progress = NonNullable<MuscleRow['progress']>;

export const testProgress = (change: Partial<Progress> = {}): Progress => ({
  ...{ status: 'progressing', change: 0.03, lifts: [], no_trend_reason: null },
  ...{ earlier_sets_per_week: 12, recent_sets_per_week: 12 },
  ...change,
});

/** A muscle as the statistics give it, for the tests of the figure. */
export const testMuscle = (change: Partial<MuscleRow> = {}): MuscleRow => ({
  muscle: 'Chest',
  region: 'chest',
  now: { sets: 48, sets_per_week: 12, days_per_week: 2, share: 0.2 },
  before: { sets: 40, sets_per_week: 10, days_per_week: 2, share: 0.2 },
  series: [12, 12, 12, 12],
  last_trained_on: '2026-12-18',
  days_since: 4,
  graded_as: 'Chest',
  range: [10, 20],
  load: { state: 'within', sets_per_week: 12, weeks: 3 },
  recent: { sets_per_week: 12, load: 'within', outlook: 'met' },
  recovery: { freshness: 1, is_ready: true, ready_at: null },
  progress: testProgress(),
  ...change,
});

export const testMuscles: Pick<MusclesOverTime, 'aim' | 'period' | 'plan' | 'run'> = {
  aim: { goal: 'buildMuscle', level: 'intermediate', is_goal_set: true, is_level_set: true },
  period: {
    from: '2026-11-30',
    to: '2026-12-22',
    days: 23,
    weeks: 4,
    before: { from: '2026-11-02', to: '2026-11-29', weeks: 4, is_partial: false },
  },
  plan: null,
  run: null,
};
