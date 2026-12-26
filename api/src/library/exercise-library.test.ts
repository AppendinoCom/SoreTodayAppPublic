import { expect, it } from 'vitest';
import { MODALITIES } from '../engine/cardio/modality.js';
import { loadExerciseLibrary } from './exercise-library.js';

it('reads the bundled library', async () => {
  const warnings: string[] = [];
  const library = await loadExerciseLibrary(undefined, (message) => warnings.push(message));
  expect(warnings).toEqual([]);
  expect(library.all.length).toBeGreaterThan(1000);
});

it("holds the exercise of every way to do cardio, the app's own entries included", async () => {
  const library = await loadExerciseLibrary();
  const missing = MODALITIES.filter(({ exerciseId }) => library.get(exerciseId) === undefined);
  expect(missing).toEqual([]);
  expect(library.get('lib.cardio-rowing')).toMatchObject({
    name: 'Rowing Machine',
    primaryMuscles: ['Cardio'],
    inputMode: 'distance',
  });
});
