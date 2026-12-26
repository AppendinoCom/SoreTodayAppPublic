import type { WeekPlan, WeekPlanDay, WeekPlanItem } from '../api/types';

/** A week of the plan for the tests: Monday 2026-12-21 to Sunday, today is the Wednesday. */
export const MONDAY = '2026-12-21';
export const TODAY = '2026-12-23';
export const FRIDAY = '2026-12-25';

const DAYS = [21, 22, 23, 24, 25, 26, 27].map((day) => `2026-12-${day}`);

export function planItem(id: string, day: string, patch: Partial<WeekPlanItem> = {}): WeekPlanItem {
  return {
    id,
    day,
    kind: 'cardio',
    sort_order: 0,
    document: { minutes: 45, cardio: { type: 'easy', modality: 'run' }, reason: 'zone2Base' },
    status: day < TODAY ? 'missed' : day === TODAY ? 'today' : 'upcoming',
    is_own: false,
    is_proposed: false,
    added_minutes: 0,
    can_move: true,
    ...patch,
  };
}

export function planWeek(
  items: readonly WeekPlanItem[] = [],
  patch: Partial<WeekPlan> = {},
  days: Partial<Record<string, Partial<WeekPlanDay>>> = {},
): WeekPlan {
  return {
    week_start: MONDAY,
    today: TODAY,
    is_current: true,
    is_managed: false,
    is_accepted: true,
    setup: {
      is_done: true,
      has_profile: true,
      goal: 'buildMuscle',
      days_per_week: 4,
      min_rest_days: 1,
    },
    lifting_from: 'smart',
    missed_yesterday: [],
    week_kind: 'normal',
    days: DAYS.map((day) => ({
      day,
      items: items.filter((item) => item.day === day),
      program_day: null,
      did: null,
      forecast: null,
      ...days[day],
    })),
    totals: {
      lifting_days_done: 0,
      lifting_days: 0,
      program_week: null,
      work_sets: 0,
      cardio_minutes_done: 0,
      cardio_minutes_ahead: 0,
      cardio_minutes_left: 0,
      cardio_minutes_target: null,
      zone2_minutes_planned: 0,
      zone_minutes_done: null,
    },
    proposals: [],
    ...patch,
  };
}
