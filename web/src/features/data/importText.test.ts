import { describe, expect, it } from 'vitest';
import { ApiProblem } from '../../api/client';
import type { ApiErrorBody, HistoryPreview, ImportedName } from '../../api/types';
import {
  appOf,
  datesText,
  exerciseCounts,
  knownText,
  nameRows,
  ownText,
  rejectionOf,
  skippedText,
  walksText,
} from './importText';

const name = (over: Partial<ImportedName>): ImportedName => ({
  name: 'Bench Press (Barbell)',
  set_count: 10,
  exercise_id: 'lib.0025',
  exercise_name: 'Barbell Bench Press',
  origin: 'matched',
  ...over,
});

const preview = (over: Partial<HistoryPreview>): HistoryPreview => ({
  format: 'hevy',
  weight_unit: 'kg',
  is_unit_stated: true,
  new_workouts: 0,
  known_workouts: 0,
  own_workouts: 0,
  set_count: 0,
  note_count: 0,
  skipped_rows: 0,
  walk_workouts: 0,
  first_day: null,
  last_day: null,
  names: [],
  ...over,
});

const problem = (body: ApiErrorBody) =>
  new ApiProblem('Title', 400, body.code ?? '', null, null, body);

describe('the names of a file', () => {
  const names = [
    name({}),
    name({ name: 'Bench Press', exercise_id: 'lib.0025' }),
    name({ name: 'Sled Drag', exercise_id: 'user.import.sled', origin: 'created' }),
    name({ name: 'sled drag', exercise_id: 'user.import.sled', origin: 'created' }),
    name({ name: 'Yoke', exercise_id: 'user.import.yoke', origin: 'created' }),
  ];

  it('put the ones nothing was found for on their own', () => {
    const { missing, found } = nameRows(names, new Map());
    expect(missing.map((row) => row.name)).toEqual(['Sled Drag', 'sled drag', 'Yoke']);
    expect(found.map((row) => row.name)).toEqual(['Bench Press (Barbell)', 'Bench Press']);
  });

  it('count an exercise once however many names it has', () => {
    expect(exerciseCounts(names, new Map())).toEqual({ known: 1, created: 2 });
  });

  it('follow what the lifter picks', () => {
    const picks = new Map([['Yoke', { id: 'lib.0025', name: 'Barbell Bench Press' }]]);
    expect(exerciseCounts(names, picks)).toEqual({ known: 1, created: 1 });
    expect(nameRows(names, picks).missing.at(-1)?.pick?.name).toBe('Barbell Bench Press');
  });
});

describe('what the preview says', () => {
  it('tells what happens to workouts that are here already', () => {
    expect(knownText(preview({ new_workouts: 5 }))).toBeNull();
    expect(knownText(preview({ new_workouts: 1200, known_workouts: 1 }))).toBe(
      '1,200 new. 1 is here from an earlier import and will be updated, not added twice.',
    );
    expect(knownText(preview({ known_workouts: 48 }))).toBe(
      'All are here from an earlier import and will be updated, not added twice.',
    );
  });

  it('tells what stays out', () => {
    expect(ownText(preview({}))).toBeNull();
    expect(ownText(preview({ own_workouts: 1 }))).toBe(
      '1 workout of this file is still in your log and stays as it is.',
    );
    expect(skippedText(0)).toBeNull();
    expect(skippedText(3)).toBe(
      '3 rows have no date, no exercise or nothing measured and stay out.',
    );
  });

  it('counts the walks', () => {
    expect(walksText(1)).toBe('1 workout of the file is only a walk.');
    expect(walksText(1234)).toBe('1,234 workouts of the file are only a walk.');
  });

  it('names the days of the file', () => {
    expect(datesText(preview({}))).toBeNull();
    expect(datesText(preview({ first_day: '2020-03-07', last_day: '2020-03-07' }))).toBe(
      'Mar 7, 2020',
    );
    expect(datesText(preview({ first_day: '2020-03-07', last_day: '2021-01-02' }))).toBe(
      'Mar 7, 2020 – Jan 2, 2021',
    );
  });
});

describe('a file that was not taken', () => {
  const hevy = appOf('hevy');

  it('names the missing column and the app it looks to be from', () => {
    const rejection = rejectionOf(
      hevy,
      problem({ code: 'history_missing_column', column: 'exercise_title', looks_like: 'strong' }),
    );
    expect(rejection.other?.name).toBe('Strong');
    expect(rejection.text).toBe(
      'This is not a Hevy export: the column “exercise_title” is missing. It looks like an export from Strong.',
    );
  });

  it('says how to go on with a file that is too long or empty', () => {
    expect(
      rejectionOf(hevy, problem({ code: 'history_too_long', max_rows: 100_000 })).text,
    ).toMatch(/more than 100,000 rows/);
    expect(rejectionOf(hevy, problem({ code: 'history_empty' })).text).toBe(
      'The file is empty. Export your history from Hevy again.',
    );
  });

  it('passes on what else the server says, and blames the file when it could not be read', () => {
    expect(rejectionOf(hevy, problem({ code: 'rate_limited' })).text).toBe('Title');
    expect(rejectionOf(hevy, new Error('no')).text).toMatch(/could not be read/);
  });
});
