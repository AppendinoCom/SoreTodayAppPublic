import { describe, expect, it } from 'vitest';
import { programSchedule, scheduleDay, withDefaultSchedule, withoutSchedule } from './schedule';
import { movedItem, substitutesOf, withSubstitutes } from './substitutes';
import {
  addTechnique,
  programTechniques,
  removeTechnique,
  techniqueUses,
  updateTechnique,
} from './techniques';
import { applyDayEdit } from './programResolve';
import { changeSlot, setField } from './slotPatches';
import { slotIn, testProgram, testSlot } from './testProgram';

describe('named techniques', () => {
  it('are added, described and, removed, leave every exercise and week', () => {
    let program = addTechnique(testProgram(), 'Myo-reps', 't1');
    program = updateTechnique(program, 't1', { description: 'Short rests' });
    expect(programTechniques(program)).toEqual([
      { id: 't1', name: 'Myo-reps', description: 'Short rests' },
    ]);
    program = applyDayEdit(program, 'd1', 'all', changeSlot('a', setField('technique', 't1')));
    program = applyDayEdit(program, 'd1', [3], changeSlot('b', setField('technique', 't1')));
    expect(techniqueUses(program, 't1')).toBe(2);
    const without = removeTechnique(program, 't1');
    expect(without.techniques).toBeUndefined();
    expect(slotIn(without, 3, 'd1', 'b')?.technique).toBeUndefined();
    expect(without).toEqual(testProgram());
  });
});

describe('the weekly schedule', () => {
  it('spreads the training days evenly over a week, as the app does', () => {
    const program = withDefaultSchedule(testProgram());
    expect(programSchedule(program).map((entry) => entry.day ?? null)).toEqual([
      'd1',
      null,
      null,
      'd2',
      null,
      null,
      null,
    ]);
    const moved = scheduleDay(scheduleDay(program, 3, ''), 4, 'd2');
    expect(programSchedule(moved)[3]).toEqual({ weekday: 4 });
    expect(programSchedule(moved)[4]).toEqual({ weekday: 5, day: 'd2' });
    expect(withoutSchedule(moved)).toEqual(testProgram());
  });

  it('takes whole weeks for more days than a week has', () => {
    const days = Array.from({ length: 9 }, (_, index) => ({
      id: `d${index}`,
      name: `Day ${index}`,
      slots: [testSlot(`s${index}`)],
    }));
    const schedule = programSchedule(withDefaultSchedule({ id: 'p', name: 'P', days }));
    expect(schedule).toHaveLength(14);
    expect(schedule.filter((entry) => entry.day)).toHaveLength(9);
    expect(schedule[7]?.weekday).toBe(1);
  });
});

describe('alternatives', () => {
  const slot = testSlot('a', { exercise: 'lib.a' });

  it("are the exercise's usual ones until the plan has its own", () => {
    expect(substitutesOf(slot, ['x'])).toEqual(['x']);
    const own = withSubstitutes(['y', 'lib.a', 'y', 'z'])(slot);
    expect(substitutesOf(own, ['x'])).toEqual(['y', 'z']);
    expect(substitutesOf(withSubstitutes([])(slot), ['x'])).toEqual([]);
    expect(withSubstitutes(null)(own)).toEqual(slot);
  });

  it('are put in order', () => {
    expect(movedItem(['a', 'b', 'c'], 2, 0)).toEqual(['c', 'a', 'b']);
    expect(movedItem(['a', 'b'], 0, 5)).toEqual(['a', 'b']);
  });
});
