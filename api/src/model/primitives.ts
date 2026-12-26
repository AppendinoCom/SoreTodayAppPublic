import { z } from 'zod';
import { KNOWN_SET_TYPES } from '../engine/set-types.js';
import { parseInstant } from '../engine/sync/instant.js';

/** An id made by the device or the API client; unique among the lifter's rows of one kind. */
export const rowId = z.string().min(1).max(200);

/** Which movement stands beside an exercise wherever it is shown. */
export const movementId = z
  .string()
  .nullable()
  .describe(
    'The library exercise whose movement it shows: the one it is, is paired with or is named like; null for one the library does not have, `-` when the lifter said it is none of them',
  );

/**
 * A moment, ISO 8601 with `Z` or an offset. The server answers in one shape, UTC with six fraction
 * digits (`2026-12-05T10:00:00.123456Z`), so moments compare as text.
 */
export const instant = z.iso
  .datetime({ offset: true })
  .overwrite((text) => parseInstant(text) ?? text)
  .meta({ example: '2026-12-05T10:00:00.000000Z' });

/** A calendar day, `2026-12-05`, in the lifter's own time zone. */
export const calendarDay = z.iso.date().meta({ example: '2026-12-05' });

export const nullableText = z.string().max(20_000).nullable().default(null);
export const nullableInstant = instant.nullable().default(null);
export const nullableInt = z.number().int().nullable().default(null);
/** Steps of an exercise: whole sentences, longer than the names of the other lists. */
export const stepList = z.array(z.string().max(2000)).max(500).default([]);
export const textList = z.array(z.string().max(200)).max(500).default([]);

/** Where in a program run something happened: all four set, or all four null. */
export const programPositionFields = {
  program_id: z.string().max(200).nullable().default(null),
  cycle: nullableInt,
  week_number: nullableInt,
  day_id: z.string().max(200).nullable().default(null),
};

interface PositionFields {
  program_id: string | null;
  cycle: number | null;
  week_number: number | null;
  day_id: string | null;
}

/** Refinement: the four position fields are either all set or all null. */
export function wholePosition(row: PositionFields, context: z.RefinementCtx): void {
  const set = [row.program_id, row.cycle, row.week_number, row.day_id].filter((v) => v !== null);
  if (set.length !== 0 && set.length !== 4) {
    context.addIssue({
      code: 'custom',
      message: 'program_id, cycle, week_number and day_id are all set or all null',
      path: ['program_id'],
    });
  }
}

export const setType = z
  .string()
  .min(1)
  .max(40)
  .describe(`Kind of set; known values: ${KNOWN_SET_TYPES.join(', ')}`);
