import { describe, expect, it } from 'vitest';
import { applySlotPatch } from './program-day.js';

/** Week 3 of a plan that progresses: its own reps, RIR going down, a third set. */
const week3 = {
  id: 's',
  exercise: 'press',
  warmups: [{ rest: 60 }],
  sets: [
    { x: 2, reps: '4-6', rir: 1 },
    { reps: '4-6', rir: 0 },
  ],
};

describe('set edits of a lasting change', () => {
  it('lay the change over the week’s own sets, as the app does', () => {
    const patch = {
      technique: 'myo',
      setEdits: [
        // RIR 3 -> 2 on the first working set of the week it was made in.
        { op: 'set', kind: 'working', index: 0, field: 'rir', from: 3, to: 2 },
        // Reps changed there apply only where a week planned the same reps.
        { op: 'set', kind: 'working', index: 1, field: 'reps', from: '8-10', to: '10-12' },
        { op: 'add', kind: 'myoRep', set: { type: 'myoRep' }, copiesLast: false },
        { op: 'add', kind: 'working', set: { reps: '8-10', rir: 3 }, copiesLast: true },
      ],
    };
    expect(applySlotPatch(week3, patch)).toEqual({
      id: 's',
      exercise: 'press',
      technique: 'myo',
      sets: [
        { type: 'warmup', rest: 60 },
        { type: 'working', reps: '4-6', rir: 0 },
        { type: 'working', reps: '4-6', rir: 1 },
        { type: 'working', reps: '4-6', rir: 0 },
        { type: 'working', reps: '4-6', rir: 0 },
        { type: 'myoRep' },
      ],
    });
  });

  it('turn a RIR target off everywhere and take away the week’s last set', () => {
    const patch = {
      setEdits: [
        { op: 'set', kind: 'working', index: 0, field: 'rir', from: 3, to: null },
        { op: 'remove', kind: 'working' },
        { op: 'remove', kind: 'drop' },
      ],
    };
    expect(applySlotPatch(week3, patch)['sets']).toEqual([
      { type: 'warmup', rest: 60 },
      { type: 'working', reps: '4-6' },
      { type: 'working', reps: '4-6', rir: 1 },
    ]);
  });
});
