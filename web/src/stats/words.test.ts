import { describe, expect, it } from 'vitest';
import {
  amountChange,
  daysAgo,
  distanceText,
  hoursText,
  muscleName,
  paceText,
  percentChange,
  recordValue,
  recoveryText,
  shareChange,
} from './words';

const metric = { weight: 'kg', distance: 'km' } as const;
const imperial = { weight: 'lb', distance: 'mi' } as const;

describe('numbers of the statistics', () => {
  it('writes changes with a true minus', () => {
    expect(percentChange(0.043)).toBe('+4%');
    expect(percentChange(-0.03)).toBe('\u22123%');
    expect(percentChange(0.001)).toBe('±0%');
    expect(amountChange(-1.25)).toBe('\u22121.2');
    expect(amountChange(0.04)).toBe('0');
    expect(shareChange(12, 10)).toBeCloseTo(0.2);
    expect(shareChange(12, 0)).toBeNull();
  });

  it('keeps to the lifter’s units', () => {
    expect(distanceText(5420, 'km')).toBe('5.42 km');
    expect(distanceText(800, 'km')).toBe('800 m');
    expect(distanceText(8046.72, 'mi')).toBe('5 mi');
    expect(paceText(300, 'km')).toBe('5:00 /km');
    expect(paceText(300, 'mi')).toBe('8:03 /mi');
    expect(paceText(240, 'km', 'per500m')).toBe('2:00 /500 m');
    expect(paceText(144, 'km', 'speed')).toBe('25 km/h');
    expect(recordValue('weight', 100, imperial)).toBe('220.5 lb');
    expect(recordValue('volume', 2450.5, metric)).toBe('2,451 kg');
  });

  it('writes sums of time in hours', () => {
    expect(hoursText(1500)).toBe('25 min');
    expect(hoursText(59940)).toBe('16 h 39 min');
    expect(hoursText(7200)).toBe('2 h');
  });
});

describe('muscles', () => {
  it('are named as in the app', () => {
    expect(muscleName('Mid Back')).toBe('Mid back');
    expect(daysAgo(0)).toBe('Today');
    expect(daysAgo(null)).toBe('Never');
  });

  it('say when they are fresh again', () => {
    const now = new Date('2026-12-22T10:00:00Z');
    const at = (ready_at: string | null, is_ready = false) =>
      recoveryText({ freshness: 0.5, is_ready, ready_at }, now);
    expect(at(null, true)).toEqual({ label: 'Fresh', tone: 'ok' });
    expect(at('2026-12-23T13:00:00Z')).toEqual({ label: 'Fresh in 1 d 3 h', tone: 'warn' });
    expect(at('2026-12-22T10:30:00Z', true)).toEqual({ label: 'Fresh in under 1 h', tone: 'bl' });
    // Up to the hour, as the phone says it, so never "1 d 24 h".
    expect(at('2026-12-22T17:10:00Z').label).toBe('Fresh in 8 h');
    expect(at('2026-12-24T09:40:00Z').label).toBe('Fresh in 2 d');
    expect(at('2026-12-23T09:10:00Z').label).toBe('Fresh in 1 d');
  });
});
