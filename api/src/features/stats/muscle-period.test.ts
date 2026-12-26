import { describe, expect, it } from 'vitest';
import { calendar, infoOf, position, set, sets, workout } from '../../testing/training-log.js';
import {
  muscleSources,
  musclesOverTime,
  muscleWork,
  regionSplit,
} from '../../engine/stats/muscle-period.js';
import { planComparison, runningWeek } from '../../engine/stats/muscle-plan.js';
import { bucketsOf, periodOf } from '../../engine/stats/period.js';
import type { ProgramWeek } from '../../engine/stats/program-weeks.js';

const log = [
  workout('2026-03-02', { bench: sets(6), squat: sets(4) }),
  workout('2026-03-09', { bench: sets(6) }),
  workout('2026-03-16', { bench: sets(4), dip: sets(2) }),
  workout('2026-03-17', { dip: [set({ type: 'drop' })] }),
];
const work = muscleWork(log, infoOf, calendar);
const period = periodOf(1, '2026-03-20', '2026-03-02', calendar);
const muscleOf = (name: string, from = period) =>
  musclesOverTime(work, from, bucketsOf(from, 'week', calendar)).find(
    (entry) => entry.muscle === name,
  );

describe('muscles over a period', () => {
  it('count sets, share and frequency now and before', () => {
    // 4 sets of the bench and half of the two and a half credited dips.
    expect(muscleOf('Chest')).toMatchObject({
      now: { sets: 5.25, setsPerWeek: 5.25, daysPerWeek: 1 },
      before: { sets: 6, daysPerWeek: 1 },
      series: [5.25],
      lastTrainedOn: '2026-03-16',
      daysSince: 4,
    });
    const shares = musclesOverTime(work, period, []).map((entry) => entry.now.share);
    expect(shares.reduce((sum, share) => sum + share, 0)).toBeCloseTo(1);
  });

  it('add up to the parts of the body, against the split before', () => {
    const split = regionSplit(musclesOverTime(work, period, []));
    expect(split.map((entry) => entry.region)).toEqual([
      'chest',
      'back',
      'shoulders',
      'arms',
      'core',
      'legs',
    ]);
    expect(split.reduce((sum, entry) => sum + entry.share, 0)).toBeCloseTo(1);
    expect(split.reduce((sum, entry) => sum + (entry.shareBefore ?? 0), 0)).toBeCloseTo(1);
    expect(split.find((entry) => entry.region === 'legs')).toMatchObject({ sets: 0, share: 0 });
    const whole = regionSplit(
      musclesOverTime(work, periodOf(null, '2026-03-20', '2026-03-02', calendar), []),
    );
    expect(whole.every((entry) => entry.shareBefore === null)).toBe(true);
  });

  it('keep the muscles that got nothing, with when they were last trained', () => {
    expect(muscleOf('Quads')).toMatchObject({
      now: { sets: 0, share: 0, daysPerWeek: 0 },
      lastTrainedOn: '2026-03-02',
      daysSince: 18,
    });
    expect(muscleOf('Calves')).toMatchObject({ lastTrainedOn: null, daysSince: null });
  });

  it('name the exercises a muscle was fed by, most sets first', () => {
    const all = periodOf(3, '2026-03-20', '2026-03-02', calendar);
    const sources = muscleSources(
      work,
      'Chest',
      all,
      bucketsOf(all, 'week', calendar),
      'exerciseId',
    );
    expect(sources).toMatchObject([
      { id: 'bench', sets: 16, series: [6, 6, 4], workouts: 3 },
      { id: 'dip', sets: 1.25, series: [0, 0, 1.25], workouts: 2, lastAt: '2026-03-17T12:00:00Z' },
    ]);
  });
});

describe('the program against what was done', () => {
  const week = (weekNumber: number, startedOn: string, isLast: boolean): ProgramWeek => ({
    programId: 'p',
    programName: 'P',
    cycle: 1,
    weekNumber,
    kind: 'normal',
    startedOn,
    planned: 2,
    done: 2,
    skipped: 0,
    isLast,
  });
  const volumes = new Map([
    [
      'p',
      [1, 2].map((weekNumber) => ({
        weekNumber,
        kind: 'normal' as const,
        workSets: 10,
        days: [],
        drops: [],
        muscles: [
          { muscle: 'Chest', sets: 8 * weekNumber, directSets: 8 * weekNumber, indirectSets: 0 },
          { muscle: 'Lats', sets: 6, directSets: 6, indirectSets: 0 },
        ],
      })),
    ],
  ]);
  const done = [
    workout('2026-03-02', { bench: sets(6) }, { position: position(1, 'a') }),
    workout('2026-03-03', { bench: sets(9) }),
    workout('2026-03-09', { bench: sets(2) }, { position: position(2, 'a') }),
  ];
  const span = { from: '2026-03-01', to: '2026-03-20' };

  it('compares the weeks behind; own workouts and the last week do not count', () => {
    const weeks = [week(1, '2026-03-02', false), week(2, '2026-03-09', true)];
    expect(planComparison(weeks, volumes, done, infoOf, span)).toEqual({
      weeks: 1,
      muscles: [
        { muscle: 'Chest', planned: 8, done: 6 },
        { muscle: 'Lats', planned: 6, done: 0 },
        { muscle: 'Triceps', planned: 0, done: 3 },
      ],
    });
    expect(planComparison([week(1, '2026-03-02', true)], volumes, done, infoOf, span)).toBeNull();
  });

  it('tells how far the running week is', () => {
    expect(
      runningWeek({ programId: 'p', cycle: 1, weekNumber: 2 }, volumes, done, infoOf)[0],
    ).toEqual({ muscle: 'Chest', planned: 16, done: 2 });
  });
});
