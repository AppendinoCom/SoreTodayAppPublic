import { describe, expect, it } from 'vitest';
import { pauseStep, unfinishedLabel } from './workoutStatus';

describe('unfinishedLabel', () => {
  it('reads a workout paused in the app as Paused, others as not finished or nothing', () => {
    expect(unfinishedLabel({ completed_at: null, paused_at: '2026-12-21T08:10:00Z' })).toBe(
      'Paused',
    );
    expect(unfinishedLabel({ completed_at: null, paused_at: null })).toBe('Not finished');
    expect(unfinishedLabel({ completed_at: null })).toBe('Not finished');
    expect(unfinishedLabel({ completed_at: '2026-12-21T09:00:00Z', paused_at: null })).toBeNull();
  });
});

describe('pauseStep', () => {
  it('pauses a workout going on, resumes a paused one and does nothing once it is finished', () => {
    expect(pauseStep({ completed_at: null, paused_at: null })).toBe('pause');
    expect(pauseStep({ completed_at: null, paused_at: '2026-12-21T08:10:00Z' })).toBe('resume');
    expect(pauseStep({ completed_at: '2026-12-21T09:00:00Z', paused_at: null })).toBeNull();
  });
});
