import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/readiness-undo.json' with { type: 'json' };
import type { JsonRecord } from '../plan/program-day.js';
import { removedAfterUndo, undonePatches, undoneSlots, type EasedMark } from './readiness-undo.js';

/** The app's cases (`fixtures/readiness-undo.json`). */
describe('Undo of what the day’s Readiness did', () => {
  it.each(shared.cases)('$name', ({ free, mark, slots, patches, then }) => {
    const undone = free
      ? undoneSlots(slots, mark as EasedMark)
      : undonePatches(slots, patches as unknown as Record<string, JsonRecord>, mark as EasedMark);
    expect(undone).toEqual(then);
  });

  it.each(shared.removed)('leaves $then of the sets out', ({ now, ours, then }) => {
    expect(removedAfterUndo(now, ours)).toEqual(then);
  });
});
