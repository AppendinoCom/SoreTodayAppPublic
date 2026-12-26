import { describe, expect, it } from 'vitest';
import type { DoneSet } from '../workout/sheet-types.js';
import type { SetTip } from './tip.js';
import { hasTarget, tipValues } from './tip-values.js';

const tip = (says: Partial<SetTip>): SetTip => ({
  ...{ type: 'working', index: 0, reason: 'aimHigher', weight: null, rir: null, seconds: null },
  ...{ repsMin: null, repsMax: null, baseWeight: null, baseReps: null, repsOff: null },
  ...{ factor: null, orMore: false, rule: null, percent: null, oneRepMax: null },
  ...says,
});
const done = (says: Partial<DoneSet>): DoneSet => ({
  ...{ type: 'working', index: 0, weight: null, weightText: null, reps: null, seconds: null },
  ...{ meters: null, rir: null, loggedAt: '2026-12-20T10:00:00Z', modifiedAt: null },
  ...says,
});
const range = { repsMin: 6, repsMax: 8 };

describe('the values a set is filled with', () => {
  it('takes the weight, and one number of reps as it is', () => {
    const says = tip({ weight: 82.5, repsMin: 8, repsMax: 8, baseReps: 6 });
    const values = { weight: 82.5, weightText: null, reps: 8, seconds: null };
    expect(tipValues(says, done({ weight: 80, reps: 6 }), null)).toEqual(values);
  });

  it.each([
    [12, 8],
    [7, 7],
    [3, 6],
  ])('brings %i reps of last time into the range as %i', (reps, expected) => {
    expect(tipValues(tip({ weight: 80, ...range }), done({ reps }), null).reps).toBe(expected);
    const based = tip({ weight: 80, ...range, baseReps: reps });
    expect(tipValues(based, done({ reps: 1 }), null).reps).toBe(expected);
  });

  it('starts at the least asked for where the set was never done', () => {
    expect(tipValues(tip({ weight: 80, ...range }), null, null).reps).toBe(6);
  });

  it('keeps the reps of last time when the tip names none', () => {
    expect(tipValues(tip({ weight: 80 }), null, null).reps).toBeNull();
    expect(tipValues(tip({ weight: 80 }), done({ reps: 9 }), null).reps).toBe(9);
  });

  it('has no top when as many as possible are asked for', () => {
    const says = tip({ weight: 60, repsMin: 5, repsMax: 5, orMore: true });
    expect(tipValues(says, done({ reps: 9 }), null).reps).toBe(9);
    expect(tipValues(says, null, null).reps).toBe(5);
  });

  it('keeps the added weight of a tip about reps alone', () => {
    const says = tip({ repsMin: 11, repsMax: 11 });
    expect(tipValues(says, done({ weight: 0, reps: 10 }), null)).toMatchObject({
      ...{ weight: 0, reps: 11 },
    });
  });

  it('holds for the time planned, and puts a time where its exercise logs it', () => {
    const hold = tip({ type: 'hold', weight: 40 });
    expect(tipValues(hold, null, 30)).toMatchObject({ weight: 40, reps: null, seconds: 30 });
    expect(tipValues(tip({ seconds: 35 }), null, null)).toMatchObject({ weight: 35, reps: null });
  });
});

describe('a tip with something to say', () => {
  it('names a weight, a time or one number of reps', () => {
    expect(hasTarget(tip({ weight: 60 }))).toBe(true);
    expect(hasTarget(tip({ seconds: 30 }))).toBe(true);
    expect(hasTarget(tip({ repsMin: 9, repsMax: 9 }))).toBe(true);
    expect(hasTarget(tip(range))).toBe(false);
    expect(hasTarget(tip({}))).toBe(false);
  });
});
