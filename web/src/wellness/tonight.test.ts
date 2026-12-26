import { describe, expect, it } from 'vitest';
import { tonightText } from './tonight';

describe('the Tonight card', () => {
  const tonight = {
    ...{ day: '2026-12-16', sleep_goal_minutes: 480 },
    ...{ needed_minutes: 554, debt_minutes: 230, bedtime: '21:45' },
  };

  it('tells when to be in bed, for how much sleep and with what debt', () => {
    expect(tonightText(tonight)).toEqual({
      title: 'In bed by 21:45',
      detail: 'for 9 h 14 min of sleep · debt 3 h 50 min',
    });
  });

  it('tells the sleep needed alone without a usual wake time', () => {
    const unknown = { ...tonight, needed_minutes: 480, debt_minutes: 0, bedtime: null };
    expect(tonightText(unknown)).toEqual({ title: '8 h of sleep', detail: 'no sleep debt' });
  });
});
