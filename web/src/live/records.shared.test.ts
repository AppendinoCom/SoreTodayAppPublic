import { describe, expect, it } from 'vitest';
import cases from '../../../fixtures/live-records.json';
import type { LiveExercise } from '../api/types';
import { liveRecords, recordTeller } from './records';
import { exercise, line, loggedAs } from './testWorkout';
import { rowKey } from './types';

/** The app's cases (`fixtures/live-records.json`), run by its tests as well. */

interface CaseSet {
  type: string;
  index: number;
  minute: number;
  weight: number | null;
  reps: number | null;
}

const at = (minute: number) => `2026-12-01T09:${String(minute).padStart(2, '0')}:00.000Z`;
const lineOf = ({ type, index, minute, weight, reps }: CaseSet) =>
  line(type, index, {
    logged: { ...loggedAs(type, index, { weight, reps }), logged_at: at(minute) },
  });

describe('the records of a workout in progress', () => {
  it.each(cases.cases)('$name', ({ best, exercises, expected }) => {
    const bests = best as Record<string, number>;
    const shown = exercises.map(({ exercise: id, slot, sets }): LiveExercise =>
      exercise(id, sets.map(lineOf), { slot_id: slot, best_weight: bests[id] ?? null }),
    );
    const names = new Map(
      shown.flatMap((each) =>
        each.lines.map((set) => [
          rowKey(each.key, set),
          `${each.exercise_id}|${each.slot_id ?? ''}|${set.type}|${set.set_index}`,
        ]),
      ),
    );
    expect([...liveRecords(shown).keys()].map((key) => names.get(key)).sort()).toEqual(expected);
  });
});

describe('telling a record', () => {
  it('happens once, and not for what the workout held when it was opened', () => {
    const set = (index: number, weight: number) =>
      line('working', index, {
        logged: { ...loggedAs('working', index, { weight, reps: 5 }), logged_at: at(index) },
      });
    const records = (...weights: number[]) =>
      liveRecords([
        exercise(
          'press',
          weights.map((w, i) => set(i, w)),
          { best_weight: 80 },
        ),
      ]);
    const tell = recordTeller();
    expect(tell(records(85))).toEqual([]);
    expect(tell(records(85, 90)).map(({ weight }) => weight)).toEqual([90]);
    expect(tell(records(85))).toEqual([]);
    expect(tell(records(85, 90))).toEqual([]);
  });
});
