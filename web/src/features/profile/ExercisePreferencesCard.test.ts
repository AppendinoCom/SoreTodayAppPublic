import { expect, it } from 'vitest';
import { testExercise } from '../../catalog/testExercise';
import type { ExerciseMark } from '../../prefs/exerciseMarks';
import { markedExercises } from './ExercisePreferencesCard';

it('lists the marked exercises by name, without those that are gone', () => {
  const marks = new Map<string, ExerciseMark>([
    ['squat', 'never'],
    ['gone', 'less'],
    ['curl', 'favorite'],
  ]);
  const byId = new Map(
    ['Squat', 'Curl', 'Row'].map((name) => {
      const id = name.toLowerCase();
      return [id, testExercise({ id, name })] as const;
    }),
  );
  expect(markedExercises(marks, byId).map(({ exercise, mark }) => [exercise.name, mark])).toEqual([
    ['Curl', 'favorite'],
    ['Squat', 'never'],
  ]);
});
