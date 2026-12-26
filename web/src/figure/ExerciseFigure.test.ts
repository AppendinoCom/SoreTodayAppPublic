import { describe, expect, it } from 'vitest';
import { workedMuscles } from './ExerciseFigure';

describe('workedMuscles', () => {
  it('tells the main muscles from the helpers', () => {
    expect(workedMuscles({ primary: ['chest'], secondary: ['triceps', 'front delts'] })).toEqual({
      main: ['Chest'],
      helpers: ['Triceps', 'Front Delts'],
    });
  });

  it('spreads a region over its muscles as the sets are counted', () => {
    expect(workedMuscles({ primary: ['Back'], secondary: ['Biceps'] })).toEqual({
      main: ['Lats', 'Mid Back'],
      helpers: ['Traps', 'Lower Back', 'Biceps'],
    });
    expect(workedMuscles({ primary: ['cardio'], secondary: [] })).toEqual({
      main: [],
      helpers: [],
    });
  });
});
