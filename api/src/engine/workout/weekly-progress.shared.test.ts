import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/weekly-progress.json' with { type: 'json' };
import type { DoneSet } from './sheet-types.js';
import { weekBeforeOf, type ProgramPlace } from './weekly-progress.js';

/** The app's cases (`fixtures/weekly-progress.json`); the percentage is counted by the web. */

const NOTHING = { weightText: null, reps: 8, seconds: null, meters: null, rir: null };
const setOf = (weight: number, index: number): DoneSet => ({
  ...{ ...NOTHING, type: 'working', index, weight },
  ...{ loggedAt: '2026-12-01T00:00:00Z', modifiedAt: null },
});
const placeOf = (at: { week: number; cycle: number; day: string }): ProgramPlace => ({
  ...{ programId: 'p', weekNumber: at.week, cycle: at.cycle, dayId: at.day },
});

describe('the week an exercise is held against', () => {
  // The case that waits for the last set is the web's: here it has something to be held against.
  const cases = shared.cases.filter(({ today }) => !today.some((weight) => weight === null));
  it.each(cases)('$name', ({ weeks, now, earlier, then }) => {
    const before = weekBeforeOf(
      now === null ? null : placeOf(now),
      { weeks },
      earlier.map((day, index) => ({
        workoutId: `w${index}`,
        startedAt: `2026-11-0${index + 1}T08:00:00Z`,
        week: placeOf(day),
        sets: day.weights.map((weight, at) => setOf(weight, at)),
      })),
    );
    expect(before).toEqual(then && { week: then.week, weight: then.weight, thisWeek: then.kind });
  });
});
