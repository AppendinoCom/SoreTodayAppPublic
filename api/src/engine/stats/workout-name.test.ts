import { describe, expect, it } from 'vitest';
import { workoutName } from './workout-name.js';

const documents = new Map([
  [
    'block',
    {
      days: [{ id: 'a', name: 'Push', slots: [] }],
      weeks: [{}, { dayNames: { a: 'Heavy push' } }],
    },
  ],
]);
const at = (weekNumber: number, dayId = 'a', programId = 'block') => ({
  name: null,
  position: { programId, cycle: 1, weekNumber, dayId },
});

describe('the name of a workout', () => {
  it('is its program day, as the week calls it', () => {
    expect(workoutName(at(1), documents)).toBe('Push');
    expect(workoutName(at(2), documents)).toBe('Heavy push');
    expect(workoutName(at(9), documents)).toBe('Push');
  });

  it('is its own for a free workout, and unknown for a day that is gone', () => {
    expect(workoutName({ name: ' Arms ', position: null }, documents)).toBe('Arms');
    expect(workoutName({ name: '', position: null }, documents)).toBeNull();
    expect(workoutName(at(1, 'gone'), documents)).toBeNull();
    expect(workoutName(at(1, 'a', 'deleted'), documents)).toBeNull();
  });
});
