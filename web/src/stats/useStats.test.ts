import { describe, expect, it } from 'vitest';
import { sourceOf } from './useStats';

describe('what a statistic is made of', () => {
  it('goes stale with its own entries, all the rest with the workouts', () => {
    expect(sourceOf('/v1/body-weights/trend')).toBe('body-weights');
    expect(sourceOf('/v1/body-measurements/trend')).toBe('body-measurements');
    expect(sourceOf('/v1/stats/training')).toBe('workouts');
  });
});
