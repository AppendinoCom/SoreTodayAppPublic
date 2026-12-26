import { describe, expect, it } from 'vitest';
import { countIn } from '../../editor/counts';
import { addWeek, duplicateProgram, newProgram } from '../../editor/program';
import { testProgram } from '../../editor/testProgram';
import { planOf } from './NewProgramDialog';

const typed = { name: ' Upper / Lower ', days: '4', byWeeks: false, weeks: '8' };

describe('a new program', () => {
  it('takes one to seven days, and two to fifty-two weeks only when it is planned by weeks', () => {
    expect(planOf(typed)).toEqual({ name: 'Upper / Lower', days: 4, weeks: 0 });
    expect(planOf({ ...typed, byWeeks: true })).toMatchObject({ weeks: 8 });
    expect(planOf({ ...typed, weeks: '99' })).toMatchObject({ weeks: 0 });
    for (const wrong of [
      { name: '  ' },
      { days: '0' },
      { days: '8' },
      { days: '' },
      { byWeeks: true, weeks: '1' },
      { byWeeks: true, weeks: '53' },
    ])
      expect(planOf({ ...typed, ...wrong }), JSON.stringify(wrong)).toBeNull();
    expect(countIn('2.5', 1, 7)).toBeNull();
  });

  it('starts with empty days by their number, and its weeks alike', () => {
    const program = newProgram('p', { name: 'Block', days: 3, weeks: 6 });
    expect(program.days.map((day) => day.name)).toEqual(['Day 1', 'Day 2', 'Day 3']);
    expect(new Set(program.days.map((day) => day.id)).size).toBe(3);
    expect(program.weeks).toEqual([{}, {}, {}, {}, {}, {}]);
    expect(newProgram('p', { name: 'Split', days: 2 })).not.toHaveProperty('weeks');
  });
});

describe('a copy of a program', () => {
  it('is the same plan under its own id and name', () => {
    const source = testProgram();
    const copy = duplicateProgram(source, 'other');
    expect(copy).toEqual({ ...source, id: 'other', name: `${source.name} (copy)` });
    expect(copy.days).not.toBe(source.days);
  });
});

describe('several weeks at once', () => {
  it('go at the end, and give a program without weeks all of them', () => {
    const source = testProgram();
    const before = source.weeks?.length ?? 0;
    expect(addWeek(source, 3).weeks).toHaveLength(before + 3);
    expect(addWeek(source, 3).weeks?.slice(0, before)).toEqual(source.weeks);
    expect(addWeek(newProgram('p'), 4).weeks).toEqual([{}, {}, {}, {}]);
  });
});
