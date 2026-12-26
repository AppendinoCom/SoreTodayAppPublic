import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/percent-edits.json' with { type: 'json' };
import { programWithFreshPercentOf, withFreshPercentOf } from './percent-slots.js';
import { plannedSetsOf } from './planned-sets.js';
import { resolveRunDay, type JsonRecord, type SlotChangeRef } from './program-day.js';
import { withAddedSet } from './slot-sets.js';

interface Case {
  name: string;
  slot: string;
  patch: JsonRecord | null;
  weeks: { maxOf: string; sets: [string, string, string | null][] }[];
}

const program = shared.program as JsonRecord;

function planOf(change: SlotChangeRef[], weekNumber: number, slotId: string) {
  const day = resolveRunDay(program, change, { cycle: 1, weekNumber, dayId: 'd' });
  const slot = day!.slots.find(({ id }) => id === slotId)!;
  return {
    maxOf: slot['percentOf'] ?? slot['exercise'],
    sets: plannedSetsOf(slot).map((set) => [set.type, set['reps'], set['percent'] ?? null]),
  };
}

/** The cases the app reads too (`fixtures/percent-edits.json`). */
describe('what a lasting change leaves of the percentages', () => {
  for (const { name, slot: slotId, patch, weeks } of shared.cases as unknown as Case[])
    it(name, () => {
      const at = { cycle: 1, weekNumber: 1, dayId: 'd', changedAt: null };
      const change = patch === null ? [] : [{ slotId, patch, ...at }];
      expect(weeks.map((_, week) => planOf(change, week + 1, slotId))).toEqual(weeks);
    });
});

describe('percentages of an edited slot', () => {
  const slot = { id: 's', exercise: 'pause-squat', percentOf: 'squat' };

  it('count from the new exercise once it is another one', () => {
    const swapped = { ...slot, exercise: 'front-squat' };
    expect(withFreshPercentOf([slot], [swapped])).toEqual([{ id: 's', exercise: 'front-squat' }]);
    const document = (slots: JsonRecord[]) => ({ days: [{ id: 'd', slots }, { id: 'rest' }] });
    expect(programWithFreshPercentOf(document([slot]), document([swapped]))).toEqual(
      document([{ id: 's', exercise: 'front-squat' }]),
    );
  });

  it('keep the maximum a client names anew, and that of an exercise that stays', () => {
    const named = { ...slot, exercise: 'box-squat', percentOf: 'front-squat' };
    expect(withFreshPercentOf([slot], [named])).toEqual([named]);
    const longer = { ...slot, sets: [{ x: 5, percent: '70' }] };
    expect(withFreshPercentOf([slot], [longer, { id: 'new', percentOf: 'squat' }])).toEqual([
      longer,
      { id: 'new', percentOf: 'squat' },
    ]);
  });

  it('go with a set that is copied', () => {
    const copied = withAddedSet({ id: 's', sets: [{ reps: '5', percent: '75-80' }] }, 'working');
    expect(copied['sets']).toEqual([{ x: 2, reps: '5', percent: '75-80' }]);
  });
});
