import { describe, expect, it } from 'vitest';
import { goalText, isGoalNear, isWeight, weightChange } from './weightText';

describe('weightChange', () => {
  it('writes a change as the app does, with a true minus', () => {
    expect(weightChange(-0.3, 'kg')).toBe('\u22120.3 kg');
    expect(weightChange(0.2000001, 'kg')).toBe('+0.2 kg');
    expect(weightChange(0.04, 'kg')).toBe('no change');
    expect(weightChange(-1, 'lb')).toBe('\u22122.2 lb');
    expect(weightChange(null, 'kg')).toBeNull();
  });
});

describe('the goal', () => {
  it('says how far it is and when it comes', () => {
    expect(goalText({ goal: 78, left: -3.1, weeks: 11.4 }, 'kg')).toBe(
      '3.1 kg to go, about 12 weeks at this rate',
    );
    expect(goalText({ goal: 78, left: 3.1, weeks: null }, 'kg')).toBe('3.1 kg to go');
    expect(goalText({ goal: 78, left: 0.02, weeks: 0 }, 'kg')).toBe('reached');
  });

  it('is drawn only where it leaves the course readable', () => {
    expect(isGoalNear(79, [81, 82.5])).toBe(true);
    expect(isGoalNear(70, [81, 82.5])).toBe(false);
    expect(isGoalNear(70, [80, 88])).toBe(true);
    expect(isGoalNear(70, [])).toBe(false);
  });
});

describe('a typed weight', () => {
  it('is a number a body can weigh', () => {
    expect(isWeight('81.4')).toBe(true);
    expect(isWeight('')).toBe(false);
    expect(isWeight('-3')).toBe(false);
    expect(isWeight('1000')).toBe(false);
  });
});
