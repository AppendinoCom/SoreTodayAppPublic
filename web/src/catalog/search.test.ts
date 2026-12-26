import { describe, expect, it } from 'vitest';
import type { ExerciseFilter } from './exerciseIndex';
import { searchCatalog } from './search';
import { testExercise } from './testExercise';

const catalog = [
  testExercise({
    id: 'lib.1',
    name: 'Barbell Curl',
    primary_muscles: ['biceps'],
    equipment: ['barbell'],
  }),
  testExercise({
    id: 'lib.2',
    name: 'Cable Curl',
    primary_muscles: ['biceps'],
    equipment: ['cable'],
  }),
  testExercise({
    id: 'lib.3',
    name: 'Leg Curl',
    primary_muscles: ['hamstrings'],
    equipment: ['machine'],
  }),
];
const ids = (query: string, filter: Partial<ExerciseFilter> = {}) =>
  searchCatalog(catalog, query, 30, filter).map((exercise) => exercise.id);

describe('the exercise library', () => {
  it('is narrowed by muscle, by equipment and by both', () => {
    expect(ids('curl', { muscles: ['biceps'] }).sort()).toEqual(['lib.1', 'lib.2']);
    expect(ids('', { equipment: ['machine'] })).toEqual(['lib.3']);
    expect(ids('', { muscles: ['biceps'], equipment: ['machine'] })).toEqual([]);
  });

  it('shows everything without a filter', () => {
    expect(ids('')).toHaveLength(3);
  });
});
