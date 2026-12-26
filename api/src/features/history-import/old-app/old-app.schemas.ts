import { z } from 'zod';
import { isTimeZone } from '../../../engine/calendar/time-zone.js';
import { calendarDay, rowId } from '../../../model/primitives.js';

const count = z.number().int().min(0);

export const oldAppFile = z
  .object({
    export: z
      .looseObject({ program: z.unknown() })
      .describe('The JSON file of "Export progress" in the old SoreToday app, as it is'),
    time_zone: z
      .string()
      .max(100)
      .refine(isTimeZone, 'Not an IANA time zone')
      .describe('The zone of the clock that a time without one was logged by'),
  })
  .meta({ id: 'OldAppFile' });
export type OldAppFile = z.output<typeof oldAppFile>;

export const oldAppPreview = z
  .object({
    program_id: rowId,
    program_name: z.string(),
    is_known_program: z
      .boolean()
      .describe('The account has a program under this id; the one of the file takes its place'),
    cycle: z.number().int().min(1).describe('The cycle of the program the lifter goes on in'),
    swap_count: count.describe('Swaps and custom exercises in the plan'),
    new_workouts: count.describe('Workouts that are not in the log yet'),
    known_workouts: count.describe(
      'Workouts an earlier import of the file brought; they are written again as the file has them',
    ),
    set_count: count,
    note_count: count,
    new_exercises: count,
    setting_count: count.describe('Settings of the old app that take the place of the ones here'),
    skipped: count.describe('Sets and notes without a date, which stay out'),
    first_day: calendarDay.nullable(),
    last_day: calendarDay.nullable(),
    warnings: z.array(z.string()).describe('What could not be carried over one to one'),
  })
  .meta({ id: 'OldAppPreview' });
export type OldAppPreview = z.output<typeof oldAppPreview>;

export const oldAppResult = z
  .object({
    ...{ program_id: rowId, program_name: z.string() },
    ...{ added_workouts: count, updated_workouts: count, set_count: count },
    ...{ created_exercises: count, note_count: count },
  })
  .meta({ id: 'OldAppImportResult' });
export type OldAppResult = z.output<typeof oldAppResult>;
