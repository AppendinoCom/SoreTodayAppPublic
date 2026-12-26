import { z } from 'zod';
import { isTimeZone } from '../../engine/calendar/time-zone.js';
import type { ForeignFormat } from '../../engine/import/foreign-history.js';
import { NAME_ORIGINS } from '../../engine/import/resolve-names.js';
import { WEIGHT_UNITS } from '../../engine/loads/lifter-unit.js';
import { problemSchema } from '../../plugins/problem.schemas.js';
import { calendarDay, rowId } from '../../model/primitives.js';

/** The longest file taken, in characters: about 100 000 sets, more than 15 years of training. */
export const MAX_FILE_CHARS = 18_000_000;
export const MAX_FILE_ROWS = 100_000;

/** The apps a history comes from, as the API names them. */
export const HISTORY_FORMATS = {
  hevy: 'hevy',
  strong: 'strong',
  fitnotes: 'fitNotes',
  fitbod: 'fitbod',
  soretoday: 'soreToday',
} as const satisfies Record<string, ForeignFormat>;
export type HistoryFormat = keyof typeof HISTORY_FORMATS;

const formatNames = Object.keys(HISTORY_FORMATS) as [HistoryFormat, ...HistoryFormat[]];
export const formatNameOf = (format: ForeignFormat): HistoryFormat =>
  formatNames.find((name) => HISTORY_FORMATS[name] === format) as HistoryFormat;

export const historyFile = z
  .object({
    format: z
      .enum(formatNames)
      .describe('The app the file was exported from; `soretoday` is this app’s own workouts.csv'),
    text: z.string().max(MAX_FILE_CHARS).describe('The CSV file, as it is'),
    weight_unit: z
      .enum(WEIGHT_UNITS)
      .optional()
      .describe(
        'The unit of the weights where the file does not say it; the lifter’s own if left out',
      ),
    time_zone: z
      .string()
      .max(100)
      .refine(isTimeZone, 'Not an IANA time zone')
      .describe('The zone of the clock the workouts were logged by, such as `Europe/Bratislava`'),
    picked: z
      .record(z.string().max(20_000), rowId)
      .default({})
      .describe('Exercises the lifter chose for names of the file, by the name'),
    include_walks: z
      .boolean()
      .default(false)
      .describe(
        'Takes in workouts that are nothing but a walk too. Only `fitbod` has them: it keeps ' +
          'every walk of the phone as a workout',
      ),
  })
  .meta({ id: 'HistoryFile' });
export type HistoryFile = z.output<typeof historyFile>;

const count = z.number().int().min(0);

const importedName = z
  .object({
    name: z.string().describe('As the file writes it'),
    set_count: count,
    exercise_id: rowId,
    exercise_name: z.string().describe('The exercise it is taken in as'),
    origin: z
      .enum(NAME_ORIGINS)
      .describe(
        '`matched` in the library or among the lifter’s exercises, `picked` by the lifter, or ' +
          '`created`: nothing fits, a new exercise of their own is made',
      ),
  })
  .meta({ id: 'ImportedName' });

export const historyPreview = z
  .object({
    format: z.enum(formatNames),
    weight_unit: z.enum(WEIGHT_UNITS).describe('The unit the weights were read in'),
    is_unit_stated: z.boolean().describe('Whether the file says its unit; when not, ask'),
    new_workouts: count.describe('Workouts that are not in the log yet'),
    known_workouts: count.describe(
      'Workouts an earlier import of the file brought; they are written again as the file has them',
    ),
    own_workouts: count.describe(
      'Workouts of this app’s own export that are still in the log; they are left out',
    ),
    set_count: count,
    note_count: count,
    skipped_rows: count.describe('Rows with no date, no exercise or nothing measured'),
    walk_workouts: count.describe(
      'Workouts of the file that are nothing but a walk; they come in only with `include_walks`',
    ),
    first_day: calendarDay.nullable(),
    last_day: calendarDay.nullable(),
    names: z.array(importedName).describe('The exercises of the file, A to Z'),
  })
  .meta({ id: 'HistoryPreview' });
export type HistoryPreview = z.output<typeof historyPreview>;

export const historyResult = z
  .object({
    added_workouts: count,
    updated_workouts: count,
    set_count: count,
    created_exercises: count,
    note_count: count,
  })
  .meta({ id: 'HistoryImportResult' });
export type HistoryResult = z.output<typeof historyResult>;

export const historyProblem = problemSchema
  .extend({
    code: z
      .string()
      .describe(
        '`history_empty`, `history_missing_column`, `history_no_sets`, `history_too_long`, ' +
          '`history_unreadable` or `unknown_exercise`',
      ),
    column: z.string().optional().describe('With history_missing_column: the column'),
    looks_like: z
      .enum(formatNames)
      .optional()
      .describe('With history_missing_column: the app the file looks to be from'),
    max_rows: count.optional().describe('With history_too_long'),
  })
  .meta({ id: 'HistoryProblem' });
