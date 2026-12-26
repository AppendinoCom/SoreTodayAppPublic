import { describe, expect, it } from 'vitest';
import type { RunDaysSkipped } from '../api/types';
import { joinNames, leftoverBehaviorOf, leftoverKey, skipText } from './runSkips';

const view = (next: RunDaysSkipped['next']): RunDaysSkipped => ({
  program_id: 'p',
  program_name: 'Four a week',
  cycle: 1,
  logged_workouts: 0,
  paused: false,
  starts_on: null,
  next,
  leftover: null,
  weeks: [
    {
      week_number: 6,
      days: [
        { week_number: 6, day_id: 'd3', day_name: 'Upper B', status: 'skipped', workout_id: null },
        { week_number: 6, day_id: 'd4', day_name: 'Lower B', status: 'skipped', workout_id: null },
      ],
    },
  ],
  skipped: [
    { week_number: 6, day_id: 'd3' },
    { week_number: 6, day_id: 'd4' },
  ],
});

describe('skip texts', () => {
  it('names the skipped days and what comes next, as the app does', () => {
    const next = { week_number: 7, day_id: 'd1', day_name: 'Upper A' };
    expect(skipText(view(next), false)).toBe('Upper B and Lower B skipped. Next: Week 7 · Upper A');
    expect(skipText(view(next), false, 'Cycle')).toContain('Next: Cycle 7 · Upper A');
    expect(skipText(view(next), true)).toBe(
      'A new week started: Upper B and Lower B skipped. Next: Week 7 · Upper A',
    );
    expect(skipText(view(null), false)).toBe('Upper B and Lower B skipped. The program is done.');
  });

  it('joins names in plain English', () => {
    expect(joinNames(['A'])).toBe('A');
    expect(joinNames(['A', 'B', 'C'])).toBe('A, B and C');
  });

  it('reads the setting and the situation key like the API', () => {
    expect(leftoverBehaviorOf('next_week')).toBe('next_week');
    expect(leftoverBehaviorOf('bogus')).toBe('ask');
    expect(leftoverKey('p', 2, 6)).toBe('p:2:6');
  });
});
