import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/guided-result.json' with { type: 'json' };
import { guidedResultOf } from './guided-result.js';

/** The app's cases (`fixtures/guided-result.json`). */
describe('how long a guided session stayed in range', () => {
  it.each(shared.cases)('$name', ({ exercises, expected }) => {
    const done = exercises.map(({ slot, sets }) => ({ slotId: slot, sets }));
    expect(guidedResultOf(shared.slots, done)).toEqual(expected);
  });
});
