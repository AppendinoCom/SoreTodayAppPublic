import { describe, expect, it } from 'vitest';
import type { MeasureSeries } from '../api/types';
import { girthsOf, girthState } from './girths';

const measured = (kind: string, change: number | null): MeasureSeries => ({
  kind,
  latest: { day: '2026-12-20', value: 40 },
  since_previous: null,
  since_start: null,
  over_period: change === null ? null : { change, since: '2026-10-01' },
  lowest: { day: '2026-12-20', value: 40 },
  highest: { day: '2026-12-20', value: 40 },
  points: [],
});

describe('girthsOf', () => {
  it('gives each muscle the circumferences around it', () => {
    const girths = girthsOf({
      series: [measured('biceps_left', 1), measured('biceps_right', 0.4), measured('waist', -2)],
    });
    expect([...girths.keys()]).toEqual(['Biceps', 'Triceps']);
    expect(girths.get('Triceps')?.map(({ change }) => change)).toEqual([1, 0.4]);
  });

  it('leaves out what was not measured in the period', () => {
    expect(girthsOf({ series: [measured('chest', null)] }).size).toBe(0);
    expect(girthsOf(undefined).size).toBe(0);
  });
});

describe('girthState', () => {
  const of = (...changes: number[]) =>
    girthState(changes.map((change) => ({ kind: 'thigh_left', change, since: '2026-10-01' })));

  it('goes by the mean of both sides and calls half a centimetre no change', () => {
    expect(of(1, 0.2)).toBe('more');
    expect(of(0.6, 0.2)).toBe('same');
    expect(of(-0.5)).toBe('less');
    expect(of()).toBeNull();
    expect(girthState(undefined)).toBeNull();
  });
});
