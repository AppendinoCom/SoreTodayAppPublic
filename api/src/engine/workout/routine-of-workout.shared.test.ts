import { describe, expect, it } from 'vitest';
import cases from '../../../../fixtures/routine-of-workout.json' with { type: 'json' };
import type { JsonRecord } from '../plan/program-day.js';
import { hasOtherShape, routineOfWorkout } from './free-plan.js';
import type { DoneExercise } from './sheet-types.js';

/** The app's cases (`fixtures/routine-of-workout.json`), run by its tests as well. */

interface CaseExercise {
  exercise: string;
  slot: string | null;
  sets: { type: string; weight?: number | null; weightText?: string | null }[];
}

const NOTHING = { weight: null, weightText: null, reps: null, seconds: null, meters: null };
const doneOf = ({ exercise, slot, sets }: CaseExercise): DoneExercise => ({
  ...{ exerciseId: exercise, slotId: slot, skipped: false, completedAt: null },
  ...{ extraSets: null, removedSets: null },
  sets: sets.map((set, index) => ({
    ...{ ...NOTHING, rir: null, loggedAt: '2026-12-01T00:00:00Z', modifiedAt: null },
    ...{ ...set, index },
  })),
});

function offerOf(stored: unknown, done: { slots: JsonRecord[] }): string | null {
  if (done.slots.length === 0) return null;
  if (stored === null) return 'save';
  return hasOtherShape(stored, done) ? 'update' : null;
}

describe('the routine a workout amounts to', () => {
  it.each(cases.cases)('$name', ({ plan, stored, exercises, expected }) => {
    let added = 0;
    const routine = routineOfWorkout(
      { plan, isFree: true, exercises: (exercises as CaseExercise[]).map(doneOf) },
      { id: 'new', name: ' Mine ' },
      () => `n${added++}`,
    );
    const { slots, ...rest } = routine;
    // The app leaves out an empty list.
    const written = slots.length === 0 ? rest : { ...rest, slots };
    expect({ routine: written, offer: offerOf(stored, routine) }).toEqual(expected);
  });
});
