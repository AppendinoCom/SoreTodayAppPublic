import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/slot-edits.json' with { type: 'json' };
import { applySlotPatch, type JsonRecord } from './program-day.js';
import { composeSlotPatches, lastingSlotPatch, slotEditPatch } from './slot-patch.js';

/** The cases the app is held to as well (`app/test/domain/edit/slot_edits_shared_test.dart`). */

/** A slot as the app writes it; the order of its fields says nothing. */
const asWritten = (slot: JsonRecord) => slotEditPatch({ id: 'none' }, slot);

describe('an edit of a slot', () => {
  it.each(shared.cases)('$name', ({ before, after, earlier, today, lasting, weeks }) => {
    expect(slotEditPatch(before, after)).toEqual(today);
    const patch = composeSlotPatches(earlier as JsonRecord | null, lastingSlotPatch(before, after));
    expect(patch).toEqual(lasting);
    for (const { planned, then } of weeks)
      expect(asWritten(applySlotPatch(planned, patch))).toEqual(asWritten(then));
  });
});
