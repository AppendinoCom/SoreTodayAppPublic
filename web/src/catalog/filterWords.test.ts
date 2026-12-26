import { describe, expect, it } from 'vitest';
import { ANY_EXERCISE, exerciseIndex } from './exerciseIndex';
import { equipmentGroups, equipmentText, muscleGroups, musclesText } from './filterWords';
import { testExercise } from './testExercise';

const index = exerciseIndex([
  testExercise({ id: 'a', name: 'Row', primary_muscles: ['Mid Back'], equipment: ['cable'] }),
  testExercise({ id: 'b', name: 'Curl', primary_muscles: ['Biceps'], equipment: ['ez-bar'] }),
  testExercise({ id: 'c', name: 'Pull-Up', primary_muscles: ['Lats'], equipment: ['body'] }),
  testExercise({ id: 'd', name: 'Odd', primary_muscles: ['Weak Point'], equipment: [] }),
]);

describe('the words of the filters', () => {
  it('name two, and count more of them', () => {
    expect(musclesText(['Biceps', 'Side Delts'])).toBe('Side delts, Biceps');
    expect(musclesText(['Biceps', 'Chest', 'Abs'])).toBe('3 muscles');
    expect(equipmentText(['ez-bar'])).toBe('Ez bar');
    expect(equipmentText(['a', 'b', 'c'])).toBe('3 kinds of equipment');
  });

  it('offer the muscles there are by region, a whole region with all of it', () => {
    const groups = muscleGroups(index, ANY_EXERCISE);
    expect(
      groups.map(({ title, options }) => [title, options.map((o) => `${o.label} ${o.count}`)]),
    ).toEqual([
      ['Back', ['Back 2', 'Lats 1', 'Mid back 1']],
      ['Arms', ['Biceps 1']],
      ['Other', ['Weak point 1']],
    ]);
  });

  it('count with the other filters and keep what is picked', () => {
    const filter = { ...ANY_EXERCISE, muscles: ['Biceps'], equipment: ['cable'] };
    expect(muscleGroups(index, filter).flatMap(({ options }) => options)).toEqual([
      { value: 'Back', label: 'Back', count: 1 },
      { value: 'Mid Back', label: 'Mid back', count: 1 },
      { value: 'Biceps', label: 'Biceps', count: 0 },
    ]);
    expect(equipmentGroups(index, filter)[0]?.options.map(({ value }) => value)).toEqual([
      'cable',
      'ez-bar',
    ]);
  });
});
