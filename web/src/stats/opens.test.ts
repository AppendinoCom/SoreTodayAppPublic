import { describe, expect, it } from 'vitest';
import { bucketPoints, opensWith } from './opens';
import { withPeriod } from './period';

const opens = opensWith((path) => withPeriod(path, '1y'));

describe('where marks lead', () => {
  it('keep the period', () => {
    expect(opens.workout('w 1').to).toBe('/progress/history/w%201?period=1y');
    expect(opens.muscleIn('Mid Back', '2026-12-07', 'week')).toEqual({
      to: '/progress/muscles/Mid%20Back?in=2026-12-07&period=1y',
      text: 'Opens this week of the muscle',
    });
    expect(opens.history({ from: '2026-12-01', to: '2026-12-31' }, true)).toEqual({
      to: '/progress?view=history&from=2026-12-01&to=2026-12-31&period=1y',
      text: 'Opens the workouts of this month',
    });
  });

  it('of a day go to its only workout, or to the day when it has more', () => {
    expect(opens.day('2026-12-07', ['a']).to).toBe('/progress/history/a?period=1y');
    expect(opens.day('2026-12-07', ['a', 'b']).to).toBe(
      '/progress?view=history&from=2026-12-07&to=2026-12-07&period=1y',
    );
  });
});

describe('bucketPoints', () => {
  const weeks = [
    { from: '2026-12-07', to: '2026-12-13', sets: 12 },
    { from: '2026-12-14', to: '2026-12-20', sets: 0 },
    { from: '2026-12-21', to: '2026-12-22', sets: 4 },
  ];
  const points = bucketPoints(
    weeks,
    '2026-12-22',
    (week) => [week.sets],
    (week, isMonth) => (week.sets > 0 ? opens.history(week, isMonth) : undefined),
  );

  it('mark the week that still runs', () => {
    expect(points.map((point) => point.isOpen)).toEqual([false, false, true]);
    expect(points.at(-1)?.note).toBe('So far');
  });

  it('lead nowhere when nothing lies behind', () => {
    expect(points.map((point) => point.opens !== undefined)).toEqual([true, false, true]);
  });
});
