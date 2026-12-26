import { describe, expect, it } from 'vitest';
import type { BodyRecovery, TodayPlan, WeekPlan } from '../../api/types';
import { FRIDAY, planItem, planWeek, TODAY } from '../../programs/testWeek';
import { isRestDay, nextTraining, readyText, whenText } from './restView';

const names = { routineName: () => undefined, catalogue: undefined };
const program = {
  ...{ program_id: 'own.split', week_number: 6, day_id: 'd4', day_name: 'Arms' },
  ...{ paused: false, has_next_day: true },
} as unknown as NonNullable<TodayPlan['program']>;
const at = (name: string) => ({
  ...{ program_id: 'own.split', week_number: 6, day_id: 'd5', name },
});
const rest = planItem('rest', TODAY, { kind: 'rest', document: {} });
const next = (week: WeekPlan) => nextTraining(week, { program, names });

describe('a rest day', () => {
  it('is one the plan keeps free, until something is trained', () => {
    expect(isRestDay(planWeek([rest]))).toBe(true);
    expect(isRestDay(planWeek([rest, planItem('run', TODAY)]))).toBe(false);
    const did = { lifting: true, work_sets: 8, cardio_minutes: 0 };
    expect(isRestDay(planWeek([rest], {}, { [TODAY]: { did } }))).toBe(false);
    // What the planner only offers is nobody's plan yet, and an empty week is no rest.
    expect(isRestDay(planWeek([{ ...rest, is_proposed: true }]))).toBe(false);
    expect(isRestDay(planWeek())).toBe(false);
    expect(isRestDay(undefined)).toBe(false);
  });

  it('is a weekday the program leaves free', () => {
    const free = planWeek([], {}, { [FRIDAY]: { program_day: at('Legs') } });
    expect(isRestDay(free)).toBe(true);
    const own = planWeek([], {}, { [TODAY]: { program_day: at('Legs') } });
    expect(isRestDay(own)).toBe(false);
  });

  it('says what is trained next and when', () => {
    const later = planItem('run', FRIDAY);
    expect(next(planWeek([rest, later]))).toEqual({
      ...{ when: 'Friday · in 2 days', title: 'Run', to: '/workouts/plan' },
    });
    const days = { '2026-12-24': { program_day: at('Legs') } };
    expect(next(planWeek([later], {}, days))).toEqual({
      ...{ when: 'Tomorrow · Thursday', title: 'Legs' },
      to: '/workouts/programs/own.split/plan?week=6&day=d5',
    });
  });

  it('goes on with the program where the week has nothing more', () => {
    const over = [rest, planItem('skipped', FRIDAY, { status: 'skipped' })];
    expect(next(planWeek(over))).toMatchObject({ when: 'Next in your program', title: 'Arms' });
    expect(nextTraining(planWeek([rest]), { program: null, names })).toBeNull();
    // One that waits is not gone on with.
    const later = { ...program, starts_on: '2027-01-04' };
    expect(nextTraining(planWeek([rest]), { program: later, names })).toBeNull();
  });
});

describe('how a part of the body stands', () => {
  const part = (freshness: number, ready_on: string | null) =>
    readyText({ part: 'legs', freshness, ready_on, ready_at: null } as Part, TODAY).label;
  type Part = BodyRecovery['parts'][number];

  it('is said by the day it is ready on', () => {
    expect(part(1, null)).toBe('Fresh');
    expect(part(0.93, null)).toBe('Almost fresh');
    expect(part(0.8, TODAY)).toBe('Ready later today');
    expect(part(0.8, '2026-12-24')).toBe('Ready tomorrow');
    expect(part(0.5, '2026-12-26')).toBe('Ready Saturday');
  });

  it('counts whole days, over a change of the clocks too', () => {
    expect(whenText('2026-03-28', '2026-03-29')).toBe('Tomorrow · Sunday');
    expect(whenText('2026-03-28', '2026-03-30')).toBe('Monday · in 2 days');
  });
});
