import { describe, expect, it } from 'vitest';
import { exerciseNameIn } from './exerciseName';

const library = new Map([['lib.squat', { name: 'Back Squat' }]]);

describe('the name of an exercise', () => {
  it('is the one in the library', () => {
    expect(exerciseNameIn(library, 'lib.squat', false)).toBe('Back Squat');
  });

  it('says that the exercise is unknown instead of its id or nothing', () => {
    expect(exerciseNameIn(library, 'lib.gone', false)).toBe('Unknown exercise');
    expect(exerciseNameIn(library, undefined, false)).toBe('Unknown exercise');
  });

  it('is empty while the library loads', () => {
    expect(exerciseNameIn(new Map(), 'lib.squat', true)).toBe('');
  });
});
