import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/workout-slots.json' with { type: 'json' };
import { openSlotFor, openSlots } from './workout-slots.js';

/** The cases the app and the web read too (`fixtures/workout-slots.json`). */
describe('the slots of a workout', () => {
  for (const { name, rows, open } of shared.cases) {
    it(name, () => {
      const taken = rows.map((row) => ('slot' in row ? (row.slot ?? null) : null));
      expect(openSlots(shared.plan, taken).map((slot) => slot['id'])).toEqual(open);
    });
  }

  it('gives a set the first open slot of its exercise, or none', () => {
    expect(openSlotFor(shared.plan, [], 'bench')).toBe('s1');
    expect(openSlotFor(shared.plan, ['s1'], 'bench')).toBe('s3');
    expect(openSlotFor(shared.plan, ['s1', 's3'], 'bench')).toBeNull();
    expect(openSlotFor(shared.plan, [], 'curl')).toBeNull();
  });
});
