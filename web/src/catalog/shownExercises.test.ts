import { readFileSync, readdirSync } from 'node:fs';
import { afterEach, describe, expect, it } from 'vitest';
import { LANGUAGES } from '../text/languages';
import { ANY_EXERCISE, exerciseIndex, findExercises } from './exerciseIndex';
import {
  englishName,
  libraryNumber,
  setExerciseNames,
  shownSteps,
  withShownNames,
} from './shownExercises';

const LIBRARY = new URL('../../../app/assets/library/', import.meta.url);
const read = <T>(file: string): T => JSON.parse(readFileSync(new URL(file, LIBRARY), 'utf8')) as T;

afterEach(() => setExerciseNames({}));

describe('the names of an answer', () => {
  const answer = () => ({
    exercises: [
      { id: 'lib.0025', name: 'Barbell Bench Press' },
      { id: 'bench', name: 'Barbell Bench Press' },
    ],
    top: { exercise_id: 'lib.0025', exercise_name: 'Barbell Bench Press' },
    exercise_names: { 'lib.0025': 'Barbell Bench Press' },
  });

  it('are translated for the exercises of the library only', () => {
    setExerciseNames({ '0025': 'Bankdrücken' });
    expect(withShownNames('/v1/exercises/catalog', answer())).toEqual({
      exercises: [
        { id: 'lib.0025', name: 'Bankdrücken' },
        { id: 'bench', name: 'Barbell Bench Press' },
      ],
      top: { exercise_id: 'lib.0025', exercise_name: 'Bankdrücken' },
      exercise_names: { 'lib.0025': 'Bankdrücken' },
    });
    expect(englishName('lib.0025')).toBe('Barbell Bench Press');
  });

  it('stay in English in a file to keep, and on an English page', () => {
    expect(withShownNames('/v1/exercises/catalog', answer())).toEqual(answer());
    setExerciseNames({ '0025': 'Bankdrücken' });
    expect(withShownNames('/v1/plan-file', answer())).toEqual(answer());
  });
});

it('finds a translated exercise by both names', () => {
  setExerciseNames({ '0025': 'Жим лёжа' });
  const { exercises } = withShownNames('/v1/exercises/catalog', {
    exercises: [
      {
        id: 'lib.0025',
        name: 'Barbell Bench Press',
        primary_muscles: ['Chest'],
        equipment: ['barbell'],
        source: 'library' as const,
        library_id: '0025',
        is_archived: false,
      },
    ],
  });
  const index = exerciseIndex(exercises);
  for (const query of ['жим', 'bench', 'bb bench'])
    expect(findExercises(index, { ...ANY_EXERCISE, query }), query).toHaveLength(1);
});

it('shows translated steps only in place of as many', () => {
  expect(shownSteps(['Lie down.', 'Press.'], ['Leg dich hin.', 'Drück.'])[0]).toBe('Leg dich hin.');
  expect(shownSteps(['My own step.'], ['Leg dich hin.', 'Drück.'])).toEqual(['My own step.']);
  expect(shownSteps(['Press.'], undefined)).toEqual(['Press.']);
  expect(libraryNumber('lib.0025')).toBe('0025');
  expect(libraryNumber('bench', '0025')).toBe('0025');
});

describe('the files of the library', () => {
  const { exercises } = read<{ exercises: { id: string; steps?: string[] }[] }>('exercises.json');
  const files = LANGUAGES.filter(({ code }) => code !== 'en').map(({ code }) => `${code}.json`);

  it.each(files)('names every exercise in %s', (file) => {
    const names = read<Record<string, string>>(`names/${file}`);
    // The cardio the app adds to the library is named there too.
    const lifting = Object.keys(names).filter((id) => !id.startsWith('cardio-'));
    expect(lifting.sort()).toEqual(exercises.map(({ id }) => id).sort());
    expect(Object.keys(names)).toContain('cardio-treadmill');
    expect(Object.values(names).filter((name) => name.trim() === '')).toEqual([]);
  });

  it.each(readdirSync(new URL('steps/', LIBRARY)))('has as many steps as English in %s', (file) => {
    const steps = read<Record<string, string[]>>(`steps/${file}`);
    const wrong = exercises.filter(
      ({ id, steps: own = [] }) => (steps[id] ?? []).length !== own.length,
    );
    expect(wrong.map(({ id }) => id)).toEqual([]);
  });
});
