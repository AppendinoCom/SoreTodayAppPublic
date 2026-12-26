import { describe, expect, it } from 'vitest';
import { stepRows, type Steps } from './stepRows';

const values = ['Yellow', 'Red', 'Green', 'Blue', 'Black'].map((label) => ({ label, color: null }));
const at = (...places: number[]): Steps => ({
  values,
  points: places.map((value, index) => ({
    ...{ value, reps: 8, workout_id: `w${index}`, started_at: '2026-12-01T08:00:00Z' },
  })),
});

describe('the steps on a list', () => {
  it('show one value around the ones used, the hardest on top', () => {
    const { rows, dots } = stepRows(at(1, 2, 2));
    expect(rows.map(({ label }) => label)).toEqual(['Blue', 'Green', 'Red', 'Yellow']);
    expect(dots.map(({ top }) => top)).toEqual([62.5, 37.5, 37.5]);
    expect(dots.map(({ left }) => left)).toEqual([4, 50, 96]);
    expect(dots.some(({ isStepDown }) => isStepDown)).toBe(false);
  });

  it('go no further than the list, and draw across before up or down', () => {
    const { rows, dots, line } = stepRows(at(4, 0));
    expect(rows).toHaveLength(5);
    expect(line).toBe('M4 10 H96 V90');
    expect(dots.map(({ isStepDown }) => isStepDown)).toEqual([false, true]);
  });

  it('stand in the middle with one workout only', () => {
    expect(stepRows(at(0)).dots[0]).toMatchObject({ left: 50, top: 75 });
  });
});
