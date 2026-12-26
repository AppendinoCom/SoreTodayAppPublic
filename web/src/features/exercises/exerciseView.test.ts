import { describe, expect, it } from 'vitest';
import type { CatalogExercise, ExerciseRow } from '../../api/types';
import { ANY_EXERCISE, exerciseIndex, type ExerciseFilter } from '../../catalog/exerciseIndex';
import { testExercise } from '../../catalog/testExercise';
import {
  catalogFilter,
  isFiltered,
  NO_PAGE_FILTER,
  otherExercises,
  sessionPoints,
  topSetText,
  trainedExercises,
} from './exerciseView';

const listed = (id: string, name: string, more: Partial<CatalogExercise> = {}) =>
  testExercise({ id, name, primary_muscles: ['Chest'], equipment: ['barbell'], ...more });
const row = (id: string, name: string): ExerciseRow => ({
  exercise_id: id,
  name,
  muscles: ['Chest'],
  is_cardio: false,
  last_at: '2026-04-20T17:00:00.000Z',
  sessions_ever: 1,
  sessions: 1,
  sessions_before: null,
  sets: 3,
  volume: 100,
  meters: 0,
  seconds: 0,
  top: null,
  one_rep_max: null,
  pace: null,
  change: null,
  measure: 'oneRepMax',
  series: [],
});

const all = [
  listed('press', 'Bench press'),
  listed('fly', 'Développé fly', { equipment: ['cable'] }),
  listed('mine', 'Zercher press', { source: 'own' }),
  listed('old', 'Old press', { is_archived: true }),
  listed('curl', 'Curl', { primary_muscles: ['Biceps'], equipment: ['dumbbell'] }),
];
const byId = new Map(all.map((exercise) => [exercise.id, exercise]));
const names = (found: { name: string | null }[]) => found.map(({ name }) => name);

describe('finding an exercise', () => {
  it('narrows the trained ones by word, muscle and equipment, an archived one included', () => {
    const rows = [row('press', 'Bench press'), row('curl', 'Curl'), row('old', 'Old press')];
    const find = (change: Partial<ExerciseFilter>) =>
      names(trainedExercises(rows, byId, { ...ANY_EXERCISE, ...change }));
    expect(find({})).toEqual(['Bench press', 'Curl', 'Old press']);
    expect(find({ query: 'press' })).toEqual(['Bench press', 'Old press']);
    expect(find({ query: 'biceps' })).toEqual(['Curl']);
    expect(find({ equipment: ['dumbbell'] })).toEqual(['Curl']);
    expect(find({ scope: 'used' })).toHaveLength(3);
    expect(find({ scope: 'mine' })).toEqual([]);
    expect(find({ lacks: new Map([['press', ['bench']]]) })).toEqual(['Curl', 'Old press']);
  });

  it('keeps a trained exercise the catalogue does not hold', () => {
    const rows = [row('gone', 'Gone press')];
    const find = (query: string) => trainedExercises(rows, byId, { ...ANY_EXERCISE, query });
    expect(find('chest press')).toEqual(rows);
    expect(find('curl')).toEqual([]);
  });

  it('has all the others there are, own ones first in a search, archived ones never', () => {
    const index = exerciseIndex(all, new Set(['curl']));
    const find = (change: Partial<ExerciseFilter>) =>
      names(otherExercises(index, { ...ANY_EXERCISE, ...change }));
    expect(find({})).toEqual(['Bench press', 'Développé fly', 'Zercher press']);
    expect(find({ query: 'press' })).toEqual(['Zercher press', 'Bench press']);
    expect(find({ query: 'curl' })).toEqual([]);
    expect(find({ scope: 'used' })).toEqual([]);
  });

  it('knows whether something is looked for, and the gym is not', () => {
    expect(isFiltered({ ...NO_PAGE_FILTER, inGym: true })).toBe(false);
    expect(isFiltered({ ...NO_PAGE_FILTER, scope: 'mine' })).toBe(true);
    const lacks = new Map([['press', ['bench']]]);
    expect(catalogFilter({ ...NO_PAGE_FILTER, inGym: true }, lacks).lacks).toBe(lacks);
    expect(catalogFilter(NO_PAGE_FILTER, lacks).lacks).toBeNull();
  });
});

describe('the best set in words', () => {
  const units = { weight: 'kg', distance: 'km' } as const;
  const top = { started_at: '', workout_id: 'w' };

  it('is the weight and reps, the reps, the distance or the time', () => {
    const text = (values: object, isCardio = false) =>
      topSetText(
        {
          is_cardio: isCardio,
          top: { ...top, weight: null, reps: null, seconds: null, meters: null, ...values },
        },
        units,
      );
    expect(text({ weight: 80, reps: 5 })).toBe('80 kg × 5');
    expect(text({ reps: 12 })).toBe('12 reps');
    expect(text({ seconds: 45 })).toBe('0:45');
    expect(text({ meters: 5000, seconds: 1500 }, true)).toBe('5 km');
    expect(topSetText({ is_cardio: false, top: null }, units)).toBeNull();
  });
});

describe('sessionPoints', () => {
  const units = { weight: 'lb', distance: 'km' } as const;
  const opens = { workout: (id: string) => ({ to: `/w/${id}`, text: 'Opens the workout' }) };

  it('gives each session its day, its value in the unit of the lifter and its workout', () => {
    const { name, points, format } = sessionPoints(
      {
        measure: 'oneRepMax',
        series: [{ at: '2026-12-21T16:30:00.000Z', workout_id: 'w1', value: 100 }],
      },
      units,
      opens,
    );
    expect(name).toBe('Est. 1RM');
    expect(points[0]).toMatchObject({
      title: 'Mon, Dec 21',
      opens: { to: '/w/w1', text: 'Opens the workout' },
    });
    expect(format(points[0]?.value ?? 0)).toBe('220.5 lb');
  });
});
