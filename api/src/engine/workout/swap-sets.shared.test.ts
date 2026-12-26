import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/swap-sets.json' with { type: 'json' };
import type { JsonRecord } from '../plan/program-day.js';
import { setsDoneBeforeSwap, type SwapExercise } from './swap-sets.js';

/** The cases the app is held to as well (`app/test/domain/workout_sheet/swap_sets_shared_test.dart`). */

type Given = (typeof shared.cases)[number]['exercises'][number];

const exerciseOf = (given: Given): SwapExercise => ({
  ...{ exerciseId: given.exercise, slotId: given.slot, sets: given.sets },
  removedSets: 'removed' in given ? (given.removed as Record<string, number[]>) : null,
});

describe('the sets another exercise does not have to do', () => {
  it.each(shared.cases)('$name', ({ slot, exercises, to, removed }) => {
    expect(setsDoneBeforeSwap(slot as JsonRecord, exercises.map(exerciseOf), to)).toEqual(removed);
  });
});
