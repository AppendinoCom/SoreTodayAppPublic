import { describe, expect, it } from 'vitest';
import type { RecentTraining, TodayPlan, Workout } from '../../api/types';
import { planItem, planWeek, TODAY } from '../../programs/testWeek';
import { dayDone, isDayBehind, recordNames } from './dayDone';

const units = { weight: 'kg', distance: 'km', effort: 'rir' } as const;
const workout = (id: string, hour: number, totals: Partial<Workout['totals']>, open = false) =>
  ({
    id,
    started_at: new Date(2026, 11, 23, hour).toISOString(),
    completed_at: open ? null : new Date(2026, 11, 23, hour + 1).toISOString(),
    totals: {
      ...{ work_sets: 0, volume: 0, exercises: 1, duration_seconds: 0, cardio_meters: 0 },
      ...{ cardio_heart_rate: null, ...totals },
    },
  }) as unknown as Workout;
const shown = {
  titleOf: ({ id }: Workout) => id,
  isCardio: ({ totals }: Workout) => totals.cardio_meters > 0,
  units,
};
const lifting = workout('Push', 8, { work_sets: 16, volume: 4200, duration_seconds: 3150 });
const run = workout('Run', 17, { work_sets: 1, duration_seconds: 1890, cardio_meters: 5200 });

describe('what was done today', () => {
  it('has every finished workout in order with its numbers, and all of them together', () => {
    const open = workout('Open', 19, {}, true);
    const before = { ...lifting, id: 'Old', started_at: new Date(2026, 11, 22, 8).toISOString() };
    const done = dayDone([open, run, lifting, before], TODAY, shown);
    expect(done?.sessions).toMatchObject([
      { title: 'Push', facts: '52 min · 16 sets · 4,200 kg', to: '/progress/history/Push' },
      { title: 'Run', facts: '31 min · 5.2 km' },
    ]);
    expect(done?.total).toBe('1 h 24 min · 16 sets · 4,200 kg · 5.2 km');
  });

  it('adds nothing up for one workout, and is nothing before the first', () => {
    expect(dayDone([lifting], TODAY, shown)?.total).toBeNull();
    expect(dayDone([], TODAY, shown)).toBeNull();
  });
});

it('names the exercises of today’s records, none of the days before', () => {
  const done = dayDone([lifting], TODAY, shown)!;
  const record = (workoutId: string, name: string) => ({
    workout_id: workoutId,
    exercise_name: name,
  });
  const latest = [record('Push', 'Bench'), record('Push', 'Bench'), record('Old', 'Squat')];
  const recent = { latest_records: latest } as unknown as RecentTraining;
  expect(recordNames(recent, done)).toEqual(['Bench']);
});

const plan = (routineId: string | null = null): Pick<TodayPlan, 'program' | 'week_plan'> => ({
  program: null,
  week_plan: { routine_id: routineId, routine_name: null, week: [] },
});
const state = (items: ReturnType<typeof planItem>[] = [], isAhead = false) => ({
  items,
  isAhead,
});
const did = (lifted: boolean) => ({
  [TODAY]: { did: { lifting: lifted, work_sets: 0, cardio_minutes: 0 } },
});

describe('a day behind the lifter', () => {
  it('has no item left, no day of the program and none begun ahead', () => {
    const at = { program_id: 'p', week_number: 1, day_id: 'a', name: 'A' };
    const week = planWeek();
    expect(isDayBehind(plan(), week, state())).toBe(true);
    expect(isDayBehind(plan(), week, state([], true))).toBe(false);
    expect(isDayBehind(plan(), week, state([planItem('run', TODAY)]))).toBe(false);
    expect(isDayBehind(plan(), week, state([planItem('run', TODAY, { status: 'done' })]))).toBe(
      true,
    );
    expect(isDayBehind(plan(), planWeek([], {}, { [TODAY]: { program_day: at } }), state())).toBe(
      false,
    );
  });

  it('keeps the routine of the week until something was lifted', () => {
    const free = { is_accepted: false };
    expect(isDayBehind(plan('r'), planWeek([], free, did(false)), state())).toBe(false);
    expect(isDayBehind(plan('r'), planWeek([], free, did(true)), state())).toBe(true);
  });
});
