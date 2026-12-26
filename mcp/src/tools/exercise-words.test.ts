import { describe, expect, it } from 'vitest';
import { COARSE_ITEMS } from '../../../api/src/engine/library/gym-items.js';
import { MUSCLE_VOCABULARY } from '../../../api/src/engine/stats/muscles.js';
import { EXERCISE_EQUIPMENT, MUSCLES } from './exercise-words.js';

describe('the words exercises are filed under', () => {
  it('are the muscles of the API', () => {
    expect(MUSCLES).toEqual(MUSCLE_VOCABULARY);
  });

  it('are the equipment of the API, and the body and the rest', () => {
    expect([...EXERCISE_EQUIPMENT].sort()).toEqual(
      [...Object.keys(COARSE_ITEMS), 'bodyweight', 'other'].sort(),
    );
  });
});
