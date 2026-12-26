import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/program-weeks.json' with { type: 'json' };
import type { JsonRecord } from './program-day.js';
import {
  sameWeeks,
  trainedConflict,
  weekNow,
  weeksAsTheyAre,
  type WeeksFrom,
} from './week-edits.js';

const program = shared.program as JsonRecord;
const weeks = weeksAsTheyAre(program);
/** The saved weeks without `week`, and with a copy of it behind it. */
const without = (week: number): WeeksFrom => weeks.filter((other) => other !== week);
const withCopy = (week: number): WeeksFrom =>
  weeks.flatMap((other) => (other === week ? [other, other] : [other]));

/** The cases the app and the web read too (`fixtures/program-weeks.json`). */
describe('edits of the weeks of a program', () => {
  for (const { name, lastTrainedWeek, remove, duplicate } of shared.trained)
    it(name, () => {
      const allowed = (edit: (week: number) => WeeksFrom) =>
        weeks.filter(
          (week) =>
            trainedConflict(program, program, edit(week), {
              week: lastTrainedWeek,
              dayIds: [],
            }) === null,
        );
      expect(allowed(without)).toEqual(remove);
      expect(allowed(withCopy)).toEqual(duplicate);
    });

  it('keeps a day that was trained', () => {
    const { dayIds, remove } = shared.trainedDays;
    const removable = shared.program.days.filter((day) => {
      const days = shared.program.days.filter((other) => other !== day);
      const edited = { ...shared.program, days } as JsonRecord;
      return trainedConflict(program, edited, weeks, { week: 0, dayIds }) === null;
    });
    expect(removable.map((day) => day.id)).toEqual(remove);
  });

  for (const { name, weeksFrom, swaps, after } of shared.edits)
    it(name, () => {
      const moved = swaps.map(([slot, cycle, week]) => [
        slot,
        cycle,
        cycle === shared.cycle ? weekNow(week as number, weeksFrom) : week,
      ]);
      expect(moved).toEqual(after);
      expect(sameWeeks(program, weeksFrom)).toBe(false);
    });

  it('leaves the swaps alone while the weeks stay', () => {
    expect(sameWeeks(program, weeks)).toBe(true);
    expect(weeks.map((week) => weekNow(week, weeks))).toEqual(weeks);
  });
});
