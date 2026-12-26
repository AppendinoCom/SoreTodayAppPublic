import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/readiness-apply.json' with { type: 'json' };
import { applySlotPatch, type JsonRecord } from '../plan/program-day.js';
import { slotIdOf } from '../workout/sheet-types.js';
import {
  easedPatches,
  easedSlots,
  easedWorkout,
  type ReadinessAnswerOf,
} from './readiness-apply.js';
import type { Patches } from './readiness-undo.js';

interface Case {
  name: string;
  free: boolean;
  level: ReadinessAnswerOf['level'];
  cardioOnly: boolean;
  band: string | null;
  score: number | null;
  slots: JsonRecord[];
  patches?: Patches;
  expected: { mark: JsonRecord; removed: Record<string, number[]> };
}

/** The app's cases (`fixtures/readiness-apply.json`). */
describe('what the day’s Readiness does to a workout as it starts', () => {
  it.each(shared.cases as unknown as Case[])('$name', (given) => {
    const { free, patches = {}, expected } = given;
    // The API is given the slots with what the workout changed in them already.
    const slots = given.slots.map((slot) => applySlotPatch(slot, patches[slotIdOf(slot)]));
    const eased = easedWorkout(slots, given);
    expect({
      mark: eased.mark,
      removed: Object.fromEntries(eased.removals.map((cut) => [cut.slot_id, cut.removed])),
      ...(free ? { slots: easedSlots(slots, eased) } : { patches: easedPatches(patches, eased) }),
    }).toEqual(expected);
  });
});
