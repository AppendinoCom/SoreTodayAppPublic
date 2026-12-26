import { describe, expect, it } from 'vitest';
import { daysPerWeekOf } from './days-per-week.js';

const day = (id: string, weeks?: number[]) => ({
  id,
  slots: [{ id: `${id}.1`, exercise: 'squat', ...(weeks && { weeks }) }],
});
const rest = (id: string) => ({ id, slots: [] });
const on = (...days: (string | null)[]) =>
  days.map((id, index) => ({ weekday: (index % 7) + 1, ...(id && { day: id }) }));

describe('how many days a week a program trains', () => {
  it('counts the days on the schedule, one trained twice twice', () => {
    const days = [day('a'), day('b')];
    expect(daysPerWeekOf({ days })).toEqual({ fewest: 2, most: 2 });
    const schedule = on('a', 'b', null, 'a', null, null, null);
    expect(daysPerWeekOf({ days, schedule })).toEqual({ fewest: 3, most: 3 });
  });

  it('gives a range where the weeks differ, each by its own part of the schedule', () => {
    const program = {
      days: [day('a', [1]), day('b', [1]), day('c', [2]), day('d', [2]), day('e', [2])],
      weeks: [{}, {}],
      schedule: on('a', 'b', null, null, null, null, null, 'c', 'd', 'e', null, null, null, null),
    };
    expect(daysPerWeekOf(program)).toEqual({ fewest: 2, most: 3 });
  });

  it('leaves out a deload week and a test of the maxima, unless there is no other', () => {
    const days = [day('a'), day('b'), day('c', [1, 2]), day('d', [1])];
    const of = (...labels: string[]) =>
      daysPerWeekOf({ days, weeks: labels.map((label) => ({ label })) });
    expect(of('Block 1', 'Taper', 'Max Testing Week')).toEqual({ fewest: 3, most: 4 });
    expect(of('Block 1', 'Semi-Deload Week', 'Block 2')).toEqual({ fewest: 2, most: 4 });
    expect(of('Deload', 'Deload', 'Max Test')).toEqual({ fewest: 2, most: 4 });
  });

  it('gives a ten-day cycle both by the calendar and by the cycle', () => {
    const days = [...'abcdefgh'].map((id) => day(id));
    const program = {
      days: [...days, rest('x'), rest('y')],
      weeks: [{}, {}],
      schedule: on('a', 'b', null, 'c', 'd', null, null),
    };
    expect(daysPerWeekOf(program)).toEqual({ fewest: 4, most: 6 });
  });

  it('has none for a program without exercises', () => {
    expect(daysPerWeekOf({ days: [rest('a')] })).toEqual({ fewest: 0, most: 0 });
  });
});
