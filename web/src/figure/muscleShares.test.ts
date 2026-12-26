import { describe, expect, it } from 'vitest';
import {
  exerciseShares as apiShares,
  MUSCLE_VOCABULARY,
} from '../../../api/src/engine/stats/muscles';
import { exerciseShares } from './muscleShares';

const sorted = (shares: Map<string, number>) => [...shares].sort(([a], [b]) => a.localeCompare(b));

describe('exerciseShares', () => {
  it("equals the API's for every pair of names of the vocabulary", () => {
    for (const main of MUSCLE_VOCABULARY)
      for (const helper of MUSCLE_VOCABULARY)
        expect(sorted(exerciseShares([main], [helper])), `${main} with ${helper}`).toEqual(
          sorted(apiShares([main], [helper])),
        );
  });

  it('gives the main muscles all of a set and the helpers half', () => {
    expect(sorted(exerciseShares(['chest'], ['front-delts', 'triceps']))).toEqual([
      ['Chest', 1],
      ['Front Delts', 0.5],
      ['Triceps', 0.5],
    ]);
  });
});
