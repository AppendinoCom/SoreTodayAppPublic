import { describe, expect, it } from 'vitest';
import { detailedSessions } from '../../engine/stats/exercise-sessions.js';
import { exerciseTable } from '../../engine/stats/exercise-table.js';
import type { LogWorkout } from '../../engine/stats/log.js';
import { periodOf } from '../../engine/stats/period.js';
import { calendar, infoOf, position, set, sets, workout } from '../../testing/training-log.js';

const programs = new Map([['p', { weeks: [{ kind: 'intro' }, {}] }]]);
const today = '2026-03-29';

function table(workouts: LogWorkout[], weeks = 4) {
  const period = periodOf(weeks, today, '2026-02-02', calendar);
  const from = Date.parse(`${period.from}T00:00:00Z`);
  const to = Date.parse(`${today}T23:59:59Z`);
  return exerciseTable({
    workouts,
    infoOf,
    programs,
    period,
    window: { from, middle: from + (to - from) / 2, to },
    calendar,
  });
}

describe('the exercises side by side', () => {
  const log = [
    workout('2026-02-10', { bench: sets(3, { weight: 90 }) }),
    workout('2026-03-03', { bench: sets(3, { weight: 90 }) }),
    workout('2026-03-06', {
      bench: sets(3, { weight: 90 }),
      run: [set({ weight: null, reps: null, seconds: 1500, meters: 5000 })],
    }),
    workout('2026-03-20', { bench: [set({ weight: 99, reps: 5 }), set({ weight: 99, reps: 3 })] }),
    workout('2026-03-22', { squat: [set({ type: 'warmup' })] }),
  ];

  it('tells sessions, the best set and the change between the halves of the period', () => {
    const [bench, run] = table(log);
    expect(bench).toMatchObject({
      exerciseId: 'bench',
      name: 'Bench',
      muscles: ['Chest'],
      isCardio: false,
      sessionsEver: 4,
      sessions: 3,
      sessionsBefore: 1,
      sets: 8,
      top: { weight: 99, reps: 5, workoutId: 'w-2026-03-20' },
      measure: 'oneRepMax',
    });
    expect(bench?.change).toBeCloseTo(0.1);
    expect(bench?.series).toHaveLength(3);
    expect(run).toMatchObject({
      isCardio: true,
      measure: 'meters',
      pace: 300,
      meters: 5000,
      change: null,
      top: { meters: 5000 },
    });
  });

  it('leaves out an exercise with warm-ups only and keeps one not done lately', () => {
    const rows = table(log, 1);
    expect(rows.map((row) => row.exerciseId)).toEqual(['bench', 'run']);
    expect(rows[1]).toMatchObject({ sessions: 0, top: null, oneRepMax: null, series: [] });
  });

  it('follows sets too long to tell a max from by their weight', () => {
    const [bench] = table([
      workout('2026-03-10', { bench: [set({ weight: 35, reps: 15 })] }),
      workout('2026-03-20', { bench: [set({ weight: 40, reps: 15 })] }),
    ]);
    expect(bench).toMatchObject({ measure: 'weight', oneRepMax: null });
    expect(bench?.series.map((point) => point.value)).toEqual([35, 40]);
  });

  it('follows what an exercise without weights has: reps, then time', () => {
    const body = { weight: null };
    const [bench] = table([
      workout('2026-03-20', { bench: [set({ ...body, reps: 12 }), set({ ...body, reps: 9 })] }),
    ]);
    expect(bench).toMatchObject({ measure: 'reps', top: { weight: null, reps: 12 } });
    const [held] = table([
      workout('2026-03-20', { bench: [set({ ...body, reps: null, seconds: 60 })] }),
    ]);
    expect(held).toMatchObject({ measure: 'seconds', top: { seconds: 60 } });
  });
});

describe('the sessions of an exercise', () => {
  it('carry the sets, the place in the program and the kind of its week', () => {
    const sessions = detailedSessions(
      [
        workout(
          '2026-03-10',
          { bench: [...sets(2), set({ type: 'warmup', weight: 40 })] },
          { position: position(1, 'a') },
        ),
        workout('2026-03-02', { bench: sets(1) }, { name: 'Push' }),
        workout('2026-03-12', { squat: sets(1) }),
      ],
      'bench',
      programs,
    );
    expect(sessions).toMatchObject([
      { name: 'Push', position: null, weekKind: 'normal', totalReps: 5 },
      { position: { weekNumber: 1 }, weekKind: 'intro', totalReps: 10, mostReps: 5 },
    ]);
    // Warm-ups first, as they were done.
    expect(sessions[1]?.sets.map((entry) => entry.type)).toEqual(['warmup', 'working', 'working']);
  });
});
