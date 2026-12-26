import { describe, expect, it } from 'vitest';
import type { MeasureSeries } from '../api/types';
import {
  isSensible,
  measureChange,
  measuredDays,
  measureGroups,
  measureText,
  storedMeasure,
} from './measures';

const series = (kind: MeasureSeries['kind'], points: Record<string, number>) =>
  ({
    kind,
    points: Object.entries(points).map(([day, value]) => ({ id: day, day, value })),
  }) as MeasureSeries;

describe('a measurement in words', () => {
  it('is in centimetres with kilograms, in inches with pounds, and body fat in percent', () => {
    expect(measureText('waist', 84.4, 'kg')).toBe('84.4 cm');
    expect(measureText('waist', 84.4, 'lb')).toBe('33.2 in');
    expect(measureText('body_fat', 17.6, 'lb')).toBe('17.6 %');
    expect(storedMeasure('waist', 33.2, 'lb')).toBeCloseTo(84.33);
    expect(storedMeasure('body_fat', 17.6, 'lb')).toBe(17.6);
  });

  it('writes a change with its sign', () => {
    expect(measureChange('waist', -1.6, 'kg')).toBe('\u22121.6 cm');
    expect(measureChange('chest', 0.04, 'kg')).toBe('±0 cm');
    expect(measureChange('chest', 2.54, 'lb')).toBe('+1 in');
  });

  it('takes only what can be measured', () => {
    expect(isSensible('waist', '82.5')).toBe(true);
    expect(isSensible('waist', ' ')).toBe(false);
    expect(isSensible('waist', '0')).toBe(false);
    expect(isSensible('body_fat', '100')).toBe(false);
  });
});

describe('measurements side by side', () => {
  const left = series('biceps_left', { '2026-04-01': 37, '2026-04-08': 37.2 });
  const right = series('biceps_right', { '2026-04-08': 37.6 });
  const waist = series('waist', { '2026-03-01': 86 });

  it('have the sides of a limb in one chart, in the app’s order', () => {
    expect(
      measureGroups([right, left, waist]).map(({ title, series: own }) => [title, own.length]),
    ).toEqual([
      ['Waist', 1],
      ['Biceps', 2],
    ]);
  });

  it('share their days, with a gap where one was not measured', () => {
    expect(measuredDays([left, right], '2026-03-15')).toEqual([
      { day: '2026-04-01', values: [37, null] },
      { day: '2026-04-08', values: [37.2, 37.6] },
    ]);
    expect(measuredDays([waist], '2026-03-15')).toEqual([]);
  });
});
