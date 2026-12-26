import { describe, expect, it } from 'vitest';
import type { StrengthTrend } from '../api/types';
import { strengthReason } from './strengthReason';
import { testProgress } from './testMuscle';

const lift = (exercise_name: string, direction: StrengthTrend['direction']): StrengthTrend => ({
  ...{ exercise_id: exercise_name, exercise_name, direction, measure: 'oneRepMax' },
  ...{ sessions: 6, counts_rir: false, change: 0 },
  earlier: { weight: 80, reps: 8, rir: null, estimate: 101, at: '2026-11-10T10:00:00Z' },
  recent: { weight: 85, reps: 8, rir: 1, estimate: 111, at: '2026-12-10T10:00:00Z' },
});
const units = { weight: 'kg', distance: 'km' } as const;
const lifts = [lift('Bench Press', 'up'), lift('Chest Fly', 'down')];
const why = (progress: Parameters<typeof testProgress>[0]) =>
  strengthReason(testProgress(progress), units)?.replaceAll('\u00a0', ' ');

describe('why the lifts of a muscle stand where they do', () => {
  it('names the lift that went the furthest its way', () => {
    expect(why({ lifts })).toBe('Bench Press: 80 kg × 8 → 85 kg × 8 · RIR 1');
    expect(why({ status: 'declining', lifts })).toMatch(/^Chest Fly: /);
  });

  it('says that nothing moved, or on how much less work it held', () => {
    expect(why({ status: 'stagnating', recent_sets_per_week: 10.5 })).toBe(
      'Same numbers on 10.5 sets a week',
    );
    expect(why({ status: 'holding', recent_sets_per_week: 8 })).toBe(
      'Strength held on fewer sets (12 → 8 a week)',
    );
    expect(why({ status: 'holding', lifts })).toBe('Bench Press up, Chest Fly down');
  });

  it('says what is missing for a trend', () => {
    const none = { status: 'notEnoughData', change: null } as const;
    expect(why({ ...none, no_trend_reason: 'notTrainedRecently' })).toBe(
      'Not trained in the last 4 weeks',
    );
    expect(why({ ...none, no_trend_reason: 'noLoads' })).toBe('No weights logged to compare');
    expect(why({ ...none, no_trend_reason: 'tooFewSessions' })).toMatch(/^Too few sessions/);
    expect(strengthReason(null, units)).toBeUndefined();
  });
});
