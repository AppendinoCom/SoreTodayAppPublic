import { describe, expect, it } from 'vitest';
import type { ProgramDocument } from '../model';
import { applyDayEdit, resolveProgramDay } from '../programResolve';
import { newSlot } from '../sets';
import { dayActions } from './deskActions';
import { programOfRoutine, routineOfProgram } from './deskDocument';

const program: ProgramDocument = {
  id: 'p',
  name: 'Plan',
  days: [
    { id: 'd1', name: 'Push', slots: [newSlot('a', 'lib.1')] },
    { id: 'd2', name: 'Pull' },
  ],
  weeks: [{}, {}, {}],
};

/** Runs one action on the day and gives back the program it left. */
function after(
  start: ProgramDocument,
  dayId: string,
  act: 'setNote' | 'setProgression',
  value: string,
) {
  let result = start;
  const day = resolveProgramDay(start, 2, dayId);
  dayActions({ program: start, dayId, day, edit: (next) => (result = next) })[act](value);
  return result;
}

describe('the note and the rule of a day', () => {
  it('are kept in the day, for every week', () => {
    const noted = after(program, 'd1', 'setNote', 'Slow on the way down ');
    const ruled = after(noted, 'd1', 'setProgression', 'double');
    for (const week of [1, 2, 3]) {
      expect(resolveProgramDay(ruled, week, 'd1')).toMatchObject({
        note: 'Slow on the way down ',
        progression: 'double',
      });
    }
    expect(ruled.days[1]).toEqual(program.days[1]);
    expect(ruled.weeks).toEqual(program.weeks);
  });

  it('stay through a later edit of the exercises and can be taken off', () => {
    const noted = after(program, 'd1', 'setNote', 'Warm up first');
    const edited = applyDayEdit(noted, 'd1', 2, (day) => ({ ...day, slots: [] }));
    expect(edited.days[0]?.note).toBe('Warm up first');
    expect('note' in (after(edited, 'd1', 'setNote', '').days[0] ?? {})).toBe(false);
  });

  it('reach the routine the desk wraps', () => {
    const wrapped = programOfRoutine({ id: 'r1', name: 'Core' });
    const next = after(wrapped, wrapped.days[0]?.id ?? '', 'setNote', 'Short rests');
    expect(routineOfProgram(next).note).toBe('Short rests');
  });
});
