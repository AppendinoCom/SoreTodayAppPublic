import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/program-weeks.json';
import { loaded, edited, savedAs, undone } from './draftHistory';
import type { ProgramDocument } from './model';
import { addWeek, duplicateWeek, flattenWeeks, moveWeek, removeWeek } from './program';
import { canDuplicateWeek, canMoveWeek, canRemoveDay, canRemoveWeek } from './trained';
import { rekeyed, weekKeysOf, weeksFrom, withoutWeekKeys } from './weekKeys';

const program: ProgramDocument = shared.program;
const WEEKS = [1, 2, 3, 4];

/** The cases the app and the API read too (`fixtures/program-weeks.json`). */
describe('weeks and days with workouts', () => {
  for (const { name, lastTrainedWeek, remove, duplicate } of shared.trained)
    it(name, () => {
      const trained = { week: lastTrainedWeek, day_ids: [] };
      expect(WEEKS.filter((week) => canRemoveWeek(trained, week))).toEqual(remove);
      expect(WEEKS.filter((week) => canDuplicateWeek(trained, week))).toEqual(duplicate);
    });

  it('keep a day that was trained', () => {
    const trained = { week: 0, day_ids: shared.trainedDays.dayIds };
    const free = program.days.map((day) => day.id).filter((id) => canRemoveDay(trained, id));
    expect(free).toEqual(shared.trainedDays.remove);
  });

  it('let a week move only among the ones to come', () => {
    const trained = { week: 2, day_ids: [] };
    expect(canMoveWeek(trained, 3, 4)).toBe(true);
    expect(canMoveWeek(trained, 4, 3)).toBe(true);
    expect(canMoveWeek(trained, 3, 2)).toBe(false);
    expect(canMoveWeek(trained, 1, 4)).toBe(false);
  });
});

describe('where each week was before the edits', () => {
  for (const { name, edits, weeksFrom: from } of shared.edits)
    it(name, () => {
      const after = (edits as { duplicate?: number; remove?: number }[]).reduce(
        (draft, edit) =>
          edit.duplicate !== undefined
            ? duplicateWeek(draft, edit.duplicate)
            : removeWeek(draft, edit.remove ?? 0),
        program,
      );
      expect(weeksFrom(after, program)).toEqual(from);
      expect(withoutWeekKeys(after)).not.toHaveProperty('weekKeys');
    });

  it('follows a move, a new week and taking the weeks off', () => {
    expect(weeksFrom(moveWeek(program, 4, 2), program)).toEqual([1, 4, 2, 3]);
    expect(weeksFrom(moveWeek(moveWeek(program, 4, 2), 2, 4), program)).toEqual(WEEKS);
    expect(weeksFrom(addWeek(program), program)).toEqual([...WEEKS, null]);
    const days = withoutWeekKeys({ ...program, weeks: undefined } as unknown as ProgramDocument);
    expect(weeksFrom(addWeek(days), days)).toEqual([1]);
    const one = { ...program, weeks: [{}] };
    expect(weeksFrom(flattenWeeks(one), one)).toEqual([1]);
  });

  it('stays right when a saved edit is taken back', () => {
    const sent = duplicateWeek(program, 2);
    const stored = { ...withoutWeekKeys(sent), weekKeys: weekKeysOf(sent) };
    const saved = savedAs(edited(loaded(program), sent, 'duplicate week 2'), sent, stored);
    const back = undone(saved).draft;
    // The copy was week 3 of what is saved now; week 3 is its week 4.
    expect(back && weeksFrom(back, stored)).toEqual([1, 2, 4, 5]);
  });

  it('is kept with a draft left in the browser', () => {
    const saved = { ...program, weekKeys: ['1', '2', '2/a', '3'] };
    const weekKeys = ['1', '2/a', '3', '3/b', 'new'];
    const draft = { ...program, weeks: weekKeys.map(() => ({})), weekKeys };
    const fresh: ProgramDocument = { ...program };
    expect(weeksFrom(rekeyed(draft, saved), fresh)).toEqual([1, 3, 4, 4, null]);
    expect(rekeyed(program, program)).toBe(program);
  });
});
