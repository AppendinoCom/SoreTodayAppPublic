import { z } from 'zod';
import { isTimeZone } from '../../engine/calendar/time-zone.js';

/** The files of the export, by the name the API gives them. */
export const CSV_FILES = {
  workouts: 'workouts.csv',
  'body-weight': 'body_weight.csv',
  measurements: 'measurements.csv',
  wellness: 'wellness.csv',
} as const;
export type CsvFileId = keyof typeof CSV_FILES;

export const csvExportParams = z.object({
  file: z.enum(Object.keys(CSV_FILES) as [CsvFileId, ...CsvFileId[]]),
});

export const csvExportQuery = z.object({
  time_zone: z
    .string()
    .max(100)
    .refine(isTimeZone, 'Not a time zone')
    .default('UTC')
    .describe('IANA time zone the moments are written in, as they have no zone in the file'),
});

export const csvText = z
  .string()
  .describe('RFC 4180, UTF-8 with a byte order mark (docs/CSV_EXPORT.md)');
