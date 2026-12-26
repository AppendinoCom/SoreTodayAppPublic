import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/exercise-search.json';
import {
  ANY_EXERCISE,
  exerciseIndex,
  findExercises,
  groupExercises,
  nameMatcher,
  recentExercises,
  type ExerciseFilter,
  type ExerciseGrouping,
} from './exerciseIndex';
import { nameWords } from './nameWords';
import { testExercise } from './testExercise';

interface SharedCase {
  name: string;
  used?: string[];
  filter?: Partial<ExerciseFilter>;
  grouping?: ExerciseGrouping;
  groups: [string, string[]][];
}

const exercises = shared.exercises.map(({ id, name, muscles, source, ...rest }) =>
  testExercise({
    ...rest,
    ...{ id, name, primary_muscles: muscles, source: source as 'library' },
    is_archived: rest.is_archived ?? false,
  }),
);
const filterOf = (change: Partial<ExerciseFilter> = {}) => ({ ...ANY_EXERCISE, ...change });

describe('the shared cases of finding exercises (the app reads them too)', () => {
  it.each(shared.words as [string, string[]][])('the words of %s', (name, words) => {
    expect([...nameWords(name)].sort()).toEqual(words);
  });

  it.each(shared.cases as unknown as SharedCase[])('$name', (each) => {
    const filter = filterOf(each.filter);
    const found = findExercises(exerciseIndex(exercises, new Set(each.used)), filter);
    const ids = found.map(({ id }) => id);
    if (filter.query !== '') {
      expect(ids.sort()).toEqual((each.groups[0]?.[1] ?? []).slice().sort());
      return;
    }
    const groups = groupExercises(found, each.grouping ?? 'alphabet', filter.muscles);
    expect(groups.map((group) => [group.title, group.exercises.map(({ id }) => id)])).toEqual(
      each.groups,
    );
  });
});

describe('finding exercises on the web', () => {
  const index = exerciseIndex(exercises);
  const found = (change: Partial<ExerciseFilter>) =>
    findExercises(index, filterOf(change)).map(({ name }) => name);

  it('puts the closest name first and the shorter before the longer', () => {
    expect(found({ query: 'pu' })).toEqual(['Pull-Up', 'Pullups']);
    expect(found({ query: 'b' })).toEqual([
      'Bench Press',
      'Barbell Romanian Deadlift',
      'Dumbbell Biceps Curl',
      'Pullups',
      'Seated Row',
    ]);
  });

  it('finds by muscle and by id too', () => {
    expect(found({ query: 'lats' })).toEqual(['Pull-Up', 'Pullups']);
    expect(found({ query: 'lib.4' })).toEqual(['Barbell Romanian Deadlift']);
  });

  it('finds a name of any other list by the same words', () => {
    const matches = nameMatcher('db curl');
    expect(['Dumbbell Biceps Curl', 'Cable Curl'].map(matches)).toEqual([true, false]);
    expect(nameMatcher(' ')('Anything')).toBe(true);
  });

  it('leaves out what the gym has no equipment for', () => {
    const lacks = new Map([['bench', ['barbell']]]);
    expect(found({ muscles: ['Chest'] })).toEqual(['Bench Press']);
    expect(found({ muscles: ['Chest'], lacks })).toEqual([]);
  });

  it('gives those trained last, the latest first', () => {
    const last = new Map([
      ['row', '2026-12-20T17:00:00Z'],
      ['own.1', '2026-12-22T17:00:00Z'],
      ['gone', '2026-12-22T18:00:00Z'],
      ['bench', '2026-12-01T17:00:00Z'],
    ]);
    const ids = (limit?: number) =>
      recentExercises(index, last, new Map([['bench', ['barbell']]]), limit).map(({ id }) => id);
    expect(ids()).toEqual(['own.1', 'row']);
    expect(ids(1)).toEqual(['own.1']);
  });
});
