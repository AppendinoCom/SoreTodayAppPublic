import { describe, expect, it } from 'vitest';
import type { RunDays } from '../../api/types';
import { otherDaysOf } from './otherDays';

type Status = RunDays['weeks'][number]['days'][number]['status'];
const day = (id: string, status: Status, week = 2) => ({
  ...{ week_number: week, day_id: id, day_name: `Day ${id}`, status, workout_id: null },
});
const run: RunDays = {
  ...{ program_id: 'p', program_name: 'P', cycle: 1, logged_workouts: 1, paused: false },
  starts_on: null,
  next: { week_number: 2, day_id: 'b', day_name: 'Day b' },
  weeks: [
    { week_number: 1, days: [day('a', 'done', 1)] },
    {
      week_number: 2,
      days: [day('a', 'done'), day('b', 'up_next'), day('r', 'rest'), day('c', 'skipped')],
    },
  ],
  leftover: null,
};

describe('the other days of the week', () => {
  it('are those of the week the program is in, without the one Home leads with', () => {
    expect(otherDaysOf(run, 'Day b')).toEqual([
      { id: 'a', title: 'Day a', state: 'done', start: null },
      {
        ...{ id: 'c', title: 'Day c', state: 'skipped' },
        start: { from: 'day', programId: 'p', week: 2, dayId: 'c' },
      },
    ]);
  });

  it('have the one up next too on a day that leads with something else', () => {
    expect(otherDaysOf(run, null).map(({ id }) => id)).toEqual(['a', 'b', 'c']);
    expect(otherDaysOf(run, 'Morning run').map(({ id }) => id)).toEqual(['a', 'b', 'c']);
  });

  it('are none while the program rests or is done', () => {
    expect(otherDaysOf({ ...run, paused: true }, null)).toEqual([]);
    expect(otherDaysOf({ ...run, starts_on: '2027-01-04' }, null)).toEqual([]);
    expect(otherDaysOf({ ...run, next: null }, null)).toEqual([]);
  });
});
