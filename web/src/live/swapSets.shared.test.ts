import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/swap-sets.json' with { type: 'json' };
import type { SlotDocument } from '../editor/model';
import { setsDoneBeforeSwap, type SwapExercise } from './swapSets';

/** The cases of the app and the API (`fixtures/swap-sets.json`). */

type Given = (typeof shared.cases)[number]['exercises'][number];

const exerciseOf = (given: Given): SwapExercise => ({
  ...{ exerciseId: given.exercise, slotId: given.slot, sets: given.sets },
  removedSets: 'removed' in given ? (given.removed as Record<string, number[]>) : {},
});

describe('the sets another exercise does not have to do', () => {
  it.each(shared.cases)('$name', ({ slot, exercises, to, removed }) => {
    expect(setsDoneBeforeSwap(slot as SlotDocument, exercises.map(exerciseOf), to)).toEqual(
      removed,
    );
  });
});
