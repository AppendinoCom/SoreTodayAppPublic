import { describe, expect, it } from 'vitest';
import { calendar, position, set, sets, workout } from '../../testing/training-log.js';
import {
  programWeeks,
  type RunProgram,
  type SkippedDay,
} from '../../engine/stats/program-weeks.js';
import {
  trainingSeries,
  trainingTimes,
  trainingTotals,
  workoutFacts,
  type PlanFacts,
} from '../../engine/stats/training-series.js';

const slot = (id: string) => ({ id, exerciseId: 'bench', sets: [{ count: 3 }] });
const program: RunProgram = {
  id: 'p',
  name: 'Upper lower',
  changes: [],
  document: {
    weeks: [{ label: 'Intro' }, {}, {}],
    days: [
      { id: 'upper', name: 'Upper', slots: [slot('a')] },
      { id: 'rest', name: 'Rest', slots: [] },
      { id: 'lower', name: 'Lower', slots: [slot('b')] },
    ],
  },
};
const programs = new Map([['p', program]]);

describe('the program weeks of the log', () => {
  const log = [
    workout('2026-03-02', { bench: sets(3) }, { position: position(1, 'upper') }),
    workout('2026-03-05', { bench: sets(3) }, { position: position(1, 'lower') }),
    workout('2026-03-17', { bench: sets(3) }, { position: position(3, 'upper') }),
  ];

  it('count every training day of a week behind and only what is settled of the last one', () => {
    const skipped: SkippedDay[] = [
      { programId: 'p', cycle: 1, weekNumber: 2, dayId: 'lower' },
      { programId: 'p', cycle: 2, weekNumber: 1, dayId: 'lower' },
    ];
    const weeks = programWeeks(log, programs, skipped, calendar);
    expect(
      weeks.map(({ weekNumber, planned, done, skipped: left }) => [
        weekNumber,
        planned,
        done,
        left,
      ]),
    ).toEqual([
      [1, 2, 2, 0],
      [2, 2, 0, 1],
      [3, 1, 1, 0],
    ]);
    expect(weeks.map((week) => week.kind)).toEqual(['intro', 'normal', 'normal']);
    // A week never trained begins where the next one does.
    expect(weeks.map((week) => week.startedOn)).toEqual(['2026-03-02', '2026-03-17', '2026-03-17']);
    expect(weeks.map((week) => week.isLast)).toEqual([false, false, true]);
  });

  it('leave out an unfinished workout and a program that is gone', () => {
    const open = workout(
      '2026-03-02',
      { bench: sets(1) },
      {
        position: position(1, 'upper'),
        completedAt: null,
      },
    );
    expect(programWeeks([open], programs, [], calendar)).toMatchObject([{ planned: 0, done: 0 }]);
    expect(programWeeks([open], new Map(), [], calendar)).toEqual([]);
  });
});

describe('training over time', () => {
  const log = [
    workout('2026-03-02', { bench: [set({ type: 'warmup' }), ...sets(3)] }),
    workout(
      '2026-03-02',
      { squat: sets(2, { weight: 50 }) },
      {
        id: 'evening',
        startedAt: '2026-03-02T18:30:00Z',
        completedAt: '2026-03-02T19:00:00Z',
      },
    ),
    workout('2026-03-12', { bench: sets(4) }, { completedAt: null, id: 'open' }),
    workout('2026-03-13', {}, { completedAt: null, id: 'empty' }),
  ];
  const facts = workoutFacts(log, new Map([['evening', 2]]), calendar);
  const plan: PlanFacts = {
    programWeeks: [],
    sessions: [
      { day: '2026-03-03', isDone: true },
      { day: '2026-03-10', isDone: false },
    ],
  };
  const span = { from: '2026-03-02', to: '2026-03-15' };

  it('adds up the span; a workout opened and left empty is none', () => {
    expect(trainingTotals(facts, plan, span)).toMatchObject({
      workouts: 3,
      trainingDays: 2,
      sets: 9,
      volume: 3 * 500 + 2 * 250 + 4 * 500,
      records: 2,
      planned: 2,
      done: 1,
      skipped: 0,
    });
  });

  it('gives every week of the span, empty ones included', () => {
    const series = trainingSeries(facts, plan, { ...span, to: '2026-03-20' }, 'week', calendar);
    expect(
      series.map(({ from, workouts, planned, done }) => [from, workouts, planned, done]),
    ).toEqual([
      ['2026-03-02', 2, 1, 1],
      ['2026-03-09', 1, 1, 0],
      ['2026-03-16', 0, 0, 0],
    ]);
    expect(series[0]?.medianSeconds).toBe(2700);
    expect(series[2]?.medianSeconds).toBeNull();
  });

  it('tells the weekday and the hour in the time of the lifter', () => {
    const east = { utcOffsetMinutes: 600, firstWeekday: 7 };
    const { weekdays, hours } = trainingTimes(
      workoutFacts(log, new Map(), east),
      { from: '2026-03-01', to: '2026-03-15' },
      east,
    );
    expect(weekdays.map((entry) => entry.weekday)).toEqual([7, 1, 2, 3, 4, 5, 6]);
    // 18:30 UTC on Monday is 04:30 on Tuesday ten hours east.
    expect(weekdays.find((entry) => entry.weekday === 2)).toMatchObject({ workouts: 1, sets: 2 });
    expect(hours[4]).toMatchObject({ hour: 4, workouts: 1 });
    expect(hours[22]).toMatchObject({ workouts: 2, sets: 7 });
  });
});
