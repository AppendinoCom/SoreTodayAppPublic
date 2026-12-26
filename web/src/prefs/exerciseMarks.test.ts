import { describe, expect, it } from 'vitest';
import { exerciseMarks, markLabel } from './exerciseMarks';

describe('the marks of exercises', () => {
  it('are read from the settings, what is no mark left out', () => {
    const marks = exerciseMarks({
      'exercisePreference.lib.0025': 'favorite',
      'exercisePreference.own.1': 'never',
      'exercisePreference.lib.2': 'sometimes',
      weightUnit: 'less',
    });
    expect([...marks]).toEqual([
      ['lib.0025', 'favorite'],
      ['own.1', 'never'],
    ]);
  });

  it('are named as in the app', () => {
    expect(markLabel('less')).toBe('Less often');
    expect(markLabel(null)).toBe('No preference');
  });
});
