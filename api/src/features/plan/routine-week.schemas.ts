import { z } from 'zod';
import { calendarDay, rowId } from '../../model/primitives.js';

const routine = {
  routine_id: z.string().nullable().describe('Null is a rest day'),
  routine_name: z.string().nullable(),
};

export const routineWeek = z
  .object({
    today: calendarDay,
    is_managed: z.boolean().describe('A coach plans the week: it is only read'),
    follows_program: z
      .boolean()
      .describe('A program runs, so its days are trained; the week of routines waits for its end'),
    weekdays: z
      .array(z.object({ weekday: z.number().int().min(1).max(7), ...routine }))
      .describe('Every week from now on, Monday first'),
    days: z
      .array(
        z
          .object({
            day: calendarDay,
            ...routine,
            moved_from: calendarDay.nullable().describe('The day whose workout was moved here'),
            moved_to: calendarDay.nullable().describe('The day its own workout was moved to'),
            is_trained: z.boolean(),
            can_move_to: z
              .array(calendarDay)
              .describe('The days of this week its workout may go to'),
          })
          .meta({ id: 'RoutineWeekDay' }),
      )
      .describe('This week with its moves, Monday first'),
    has_moves: z.boolean(),
  })
  .meta({ id: 'RoutineWeek' });

export const weekdayParams = z.object({ weekday: z.coerce.number().int().min(1).max(7) });

export const weekdayBody = z
  .object({ routine_id: rowId.nullable().describe('Null makes it a rest day') })
  .meta({ id: 'RoutineWeekdayWrite' });

export const dayMoveBody = z
  .object({ from: calendarDay, to: calendarDay })
  .describe('The workout of one day of this week goes to another; two days with one each trade')
  .meta({ id: 'RoutineWeekMove' });

export type RoutineWeekView = z.output<typeof routineWeek>;
