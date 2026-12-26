import { describe, expect, it } from 'vitest';
import type { CatalogExercise } from '../api/types';
import {
  blankOwnExercise,
  OWN_INPUT_MODES,
  catalogEquipment,
  ownExerciseBody,
  ownExerciseForm,
} from './ownExercise';
import { testExercise } from './testExercise';

const exercise = (change: Partial<CatalogExercise>) => testExercise({ source: 'own', ...change });

describe('own exercise form', () => {
  it('needs a name and sends the rest as lists', () => {
    expect(ownExerciseBody({ ...blankOwnExercise, name: '  ' })).toBeNull();
    expect(
      ownExerciseBody({
        ...blankOwnExercise,
        name: ' Landmine Press ',
        muscles: ['Shoulders', 'Triceps'],
        helpers: ['Abs', 'Triceps'],
        video: ' youtu.be/dQw4w9WgXcQ ',
      }),
    ).toEqual({
      name: 'Landmine Press',
      primary_muscles: ['Shoulders', 'Triceps'],
      // A main muscle does not help itself.
      secondary_muscles: ['Abs'],
      equipment: [],
      input_mode: 'numeric',
      video_url: 'https://youtu.be/dQw4w9WgXcQ',
    });
  });

  it('is not sent with a video that is no link; a cleared one is taken away', () => {
    const form = ownExerciseForm(exercise({ name: 'Sled', video_url: 'https://a.b/c' }));
    expect(ownExerciseBody({ ...form, video: 'hello' }, form)).toBeNull();
    expect(ownExerciseBody({ ...form, video: ' ' }, form)).toEqual({
      name: 'Sled',
      video_url: null,
    });
  });

  it('drops a helper that became a main muscle', () => {
    const form = ownExerciseForm(exercise({ name: 'Dip', secondary_muscles: ['Chest', 'Abs'] }));
    expect(ownExerciseBody({ ...form, muscles: ['Chest'] }, form)).toEqual({
      name: 'Dip',
      primary_muscles: ['Chest'],
      secondary_muscles: ['Abs'],
    });
  });

  it('renames an exercise and leaves the rest of it alone', () => {
    const form = ownExerciseForm(
      exercise({
        name: 'Sled',
        primary_muscles: ['Quads', 'Glutes'],
        equipment: ['Sled', 'Rope'],
        input_mode: 'distance',
      }),
    );
    expect(form).toEqual({
      name: 'Sled',
      muscles: ['Quads', 'Glutes'],
      helpers: [],
      equipment: ['Sled', 'Rope'],
      inputMode: 'distance',
      video: '',
    });
    expect(ownExerciseBody({ ...form, name: 'Sled push' }, form)).toEqual({ name: 'Sled push' });
    expect(ownExerciseBody({ ...form, equipment: ['Sled'] }, form)).toEqual({
      name: 'Sled',
      equipment: ['Sled'],
    });
  });

  it('keeps a way of logging it does not offer until another is picked', () => {
    const form = ownExerciseForm(exercise({ name: 'Band', input_mode: 'choice' }));
    expect(ownExerciseBody({ ...form, name: 'Bands' }, form)).toEqual({ name: 'Bands' });
    expect(ownExerciseBody({ ...form, inputMode: 'text' }, form)?.input_mode).toBe('text');
  });

  it('reads an exercise without a way of logging as weight and reps', () => {
    expect(ownExerciseForm(exercise({})).inputMode).toBe('numeric');
    expect(OWN_INPUT_MODES.map((mode) => mode.value)).toEqual([
      'numeric',
      'text',
      'time',
      'distance',
    ]);
  });

  it('lists the equipment of the catalog once each, sorted', () => {
    expect(
      catalogEquipment([
        exercise({ equipment: ['Bench', 'Barbell'] }),
        exercise({ equipment: ['Barbell'] }),
      ]),
    ).toEqual(['Barbell', 'Bench']);
  });
});
