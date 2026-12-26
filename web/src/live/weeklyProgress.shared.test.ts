import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/weekly-progress.json';
import { exercise, line, loggedAs } from './testWorkout';
import { weeklyProgressOf } from './weeklyProgress';

/**
 * The app's cases (`fixtures/weekly-progress.json`); what they are held against is the API's part,
 * tested there.
 */
describe('the weekly progress of an exercise', () => {
  const said = shared.cases.filter(({ then }) => then !== null);
  it.each(said)('$name', ({ today, then }) => {
    const sets = today.map((weight, index) =>
      line('working', index, {
        planned: { type: 'working' },
        logged: loggedAs('working', index, { weight, reps: 8 }),
      }),
    );
    const { week, weight, kind, percent } = then!;
    const before = { week, weight, this_week: kind as 'normal' };
    expect(weeklyProgressOf(exercise('Bench', sets, { week_before: before }))).toMatchObject({
      ...{ week, before: weight, kind, percent },
    });
  });

  it('waits for the last planned set and leaves out the ones added', () => {
    const planned = { type: 'working' as const };
    const sets = [
      line('working', 0, { planned, logged: loggedAs('working', 0, { weight: 80 }) }),
      line('working', 1, { planned }),
      line('working', 2, { extra: true, logged: loggedAs('working', 2, { weight: 80 }) }),
    ];
    const week_before = { week: 1, weight: 80, this_week: 'normal' as const };
    expect(weeklyProgressOf(exercise('Bench', sets, { week_before }))).toBeNull();
    expect(weeklyProgressOf(exercise('Bench', sets.slice(0, 1)))).toBeNull();
  });
});
