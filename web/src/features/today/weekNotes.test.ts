import { describe, expect, it } from 'vitest';
import type { WeekPlan } from '../../api/types';
import { TEST_CATALOGUE } from '../../cardio/testCatalogue';
import { planWeek, TODAY } from '../../programs/testWeek';
import { missedText, recoveringOf, weekSumText } from './weekNotes';

const week = (totals: Partial<WeekPlan['totals']>) =>
  planWeek([], { totals: { ...planWeek().totals, ...totals } });

describe('what the week adds up to', () => {
  it('has the days of lifting and the minutes of cardio against the plan', () => {
    const planned = { lifting_days: 4, lifting_days_done: 2 };
    const cardio = { cardio_minutes_done: 45, cardio_minutes_target: 90 };
    expect(weekSumText(week({ ...planned, ...cardio }), false)).toBe(
      '2 of 4 lifting days · 45 of 90 min cardio',
    );
    expect(weekSumText(week({ cardio_minutes_done: 31, cardio_minutes_target: null }), false)).toBe(
      '31 min cardio',
    );
    expect(weekSumText(week({ lifting_days: 1, lifting_days_done: 1 }), false)).toMatch(
      /^1 lifting day/,
    );
  });

  it('says which week of the program the days are of, or that they are of its cycle', () => {
    const totals = { lifting_days: 8, lifting_days_done: 1, cardio_minutes_target: null };
    const ofProgram = { ...totals, program_week: 6 };
    expect(weekSumText(week(ofProgram), true)).toBe('1 of 8 workouts this cycle');
    expect(weekSumText(week(ofProgram), false)).toBe('Week 6: 1 of 8 lifting days');
    expect(weekSumText(week(totals), true)).toBe('1 of 8 lifting days');
  });

  it('is nothing for a week with nothing in it', () => {
    expect(weekSumText(week({ cardio_minutes_target: null }), false)).toBeNull();
  });
});

it('names what yesterday left undone', () => {
  const names = {
    catalogue: TEST_CATALOGUE,
    routineName: (id: string) => (id === 'r' ? 'Push' : undefined),
  };
  const missed: WeekPlan['missed_yesterday'] = [
    { kind: 'strength', document: { strength: { source: 'routine', routineId: 'r' } } },
    { kind: 'cardio', document: { cardio: { type: 'easy', modality: 'run' } } },
  ];
  expect(missedText({ missed_yesterday: missed }, names)).toBe('Push, Run outside');
  expect(missedText({ missed_yesterday: [] }, names)).toBeNull();
});

it('says when the most tired muscles are ready', () => {
  const tired = [
    { muscle: 'Quads', freshness: 0.2, ready_at: null, ready_on: '2026-12-26' },
    { muscle: 'Biceps', freshness: 0.5, ready_at: null, ready_on: '2026-12-24' },
    { muscle: 'Chest', freshness: 0.8, ready_at: null, ready_on: TODAY },
  ];
  expect(recoveringOf({ parts: [], tired }, TODAY, 3).map(({ ready }) => ready)).toEqual([
    'ready Saturday',
    'ready tomorrow',
    'ready later today',
  ]);
  expect(recoveringOf({ parts: [], tired }, TODAY)).toHaveLength(2);
});
