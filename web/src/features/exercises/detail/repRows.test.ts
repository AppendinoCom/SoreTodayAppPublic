import { describe, expect, it } from 'vitest';
import type { ExerciseProgress } from '../../../api/types';
import { bestForMax, repRows } from './repRows';

type RepRecord = ExerciseProgress['rep_records'][number];

const record = (reps: number, weight: number, setReps: number, workout: string) =>
  ({
    reps,
    weight,
    set_reps: setReps,
    workout_id: workout,
    started_at: '2026-04-20T17:00:00.000Z',
  }) as RepRecord;

describe('repRows', () => {
  it('puts the counts one set holds together, and nothing else', () => {
    const rows = repRows([
      record(1, 105, 1, 'a'),
      record(2, 100, 5, 'a'),
      record(3, 100, 5, 'a'),
      record(4, 100, 5, 'b'),
    ]);
    expect(rows.map(({ reps, record: { weight } }) => [reps, weight])).toEqual([
      ['1', 105],
      ['2\u20133', 100],
      ['4', 100],
    ]);
    expect(repRows([])).toEqual([]);
  });
});

describe('bestForMax', () => {
  it('picks the set worth the most, not the heaviest one', () => {
    const best = bestForMax([record(1, 105, 1, 'a'), record(2, 100, 5, 'b')]);
    expect(best?.weight).toBe(100);
  });

  it('leaves out sets past twelve reps', () => {
    expect(bestForMax([record(1, 60, 20, 'a')])).toBeUndefined();
    expect(bestForMax([])).toBeUndefined();
  });
});
