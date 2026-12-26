import { afterEach, beforeEach, expect, it } from 'vitest';
import { setPlanTexts } from '../text/planTexts';
import { setExerciseNames, withShownNames } from './shownExercises';

beforeEach(() =>
  setPlanTexts({
    ...{ Push: 'Tlaky', 'Day 1: Arm Day': 'Deň 1: Ruky', 'DB Curl': 'Zdvih s jednoručkami' },
    'Elbows by your sides.': 'Lakte pri tele.',
  }),
);

afterEach(() => {
  setPlanTexts({});
  setExerciseNames({});
});

const day = () => ({
  id: 'd1',
  name: 'Day 1: Arm Day',
  slots: [{ id: 's1', exercise: 'db-curl', note: 'Elbows by your sides.' }],
});

it('says a ready-made plan whole', () => {
  const answer = { name: 'Push', week: { days: [day()] } };
  expect(withShownNames('/v1/catalog/plans/x', answer)).toEqual({
    name: 'Tlaky',
    week: {
      days: [
        {
          ...{ id: 'd1', name: 'Deň 1: Ruky' },
          slots: [{ id: 's1', exercise: 'db-curl', note: 'Lakte pri tele.' }],
        },
      ],
    },
  });
});

it('leaves what an editor sends back as it is stored', () => {
  const answer = { program: { id: 'p1', name: 'Push', document: { days: [day()] } } };
  expect(withShownNames('/v1/programs/p1', structuredClone(answer))).toEqual(answer);
});

it('says the names beside a workout, but not the word a lifter chose for a routine', () => {
  const answer = { day_name: 'Day 1: Arm Day', routine_name: 'Push', name: 'Push' };
  expect(withShownNames('/v1/home', answer)).toEqual({
    ...{ day_name: 'Deň 1: Ruky', routine_name: 'Push', name: 'Push' },
  });
});

it('names the exercises a program brought, not those of the lifter', () => {
  const own = '0198c0de-0000-7000-8000-000000000000';
  const answer = {
    exercises: [
      { id: 'db-curl', name: 'DB Curl', source: 'program' },
      { id: own, name: 'DB Curl', source: 'own' },
    ],
    exercise_names: { 'db-curl': 'DB Curl', [own]: 'DB Curl' },
  };
  expect(withShownNames('/v1/exercises/catalog', answer)).toEqual({
    exercises: [
      { id: 'db-curl', name: 'Zdvih s jednoručkami', source: 'program' },
      { id: own, name: 'DB Curl', source: 'own' },
    ],
    exercise_names: { 'db-curl': 'Zdvih s jednoručkami', [own]: 'DB Curl' },
  });
});
