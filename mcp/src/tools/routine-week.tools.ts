import { z } from 'zod';
import { withoutEmpty } from '../compact.js';
import { tool } from './tool.js';

/** The lifter's own week of routines, for training without a program. */

interface ApiRoutineWeek {
  is_managed: boolean;
  follows_program: boolean;
  weekdays: { weekday: number; routine_id: string | null; routine_name: string | null }[];
  days: {
    day: string;
    routine_id: string | null;
    routine_name: string | null;
    moved_from: string | null;
    is_trained: boolean;
  }[];
}

const NAMES = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

const weekOf = (week: ApiRoutineWeek) => ({
  managed_by_coach: week.is_managed,
  waits_for_program: week.follows_program,
  every_week: week.weekdays.map(({ weekday, routine_id, routine_name }) => ({
    weekday: NAMES[weekday - 1] ?? String(weekday),
    ...(routine_id === null ? { rest: true } : { routine_id, routine: routine_name }),
  })),
  this_week: week.days.map(({ day, routine_id, routine_name, moved_from, is_trained }) =>
    withoutEmpty({
      ...{ day, routine_id, routine: routine_name, moved_from },
      trained: is_trained || null,
    }),
  ),
});

export const getRoutineWeek = tool({
  name: 'get_routine_week',
  title: 'Get the week of routines',
  description:
    'Which routine the lifter trains on which weekday, and this week with its moves. Only for training without a program: while one is followed (waits_for_program) its days are trained instead.',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    return weekOf(await api.get<ApiRoutineWeek>('v1/routine-week'));
  },
});

export const setRoutineWeekday = tool({
  name: 'set_routine_weekday',
  title: 'Put a routine on a weekday',
  description: 'Puts a routine on a weekday of every week, or makes it a rest day.',
  access: 'write',
  input: z.object({
    weekday: z.enum(NAMES as [string, ...string[]]),
    routine_id: z.string().min(1).max(200).nullable().describe('null: a rest day'),
  }),
  async run({ api }, { weekday, routine_id }) {
    const path = `v1/routine-week/weekdays/${NAMES.indexOf(weekday) + 1}`;
    return weekOf(await api.send<ApiRoutineWeek>('PUT', path, { routine_id }));
  },
});

export const routineWeekTools = [getRoutineWeek, setRoutineWeekday];
