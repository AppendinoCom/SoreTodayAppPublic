import { z } from 'zod';
import { COLLECTIONS, type Collection } from '../../engine/sync/collections.js';
import { ERASED_PARTS } from '../../db/row-writer.js';
import { instant, rowId } from '../../model/primitives.js';
import { isDayKeyed, ROW_DATA, rowIdOf } from '../../model/rows.js';

const collection = z.enum(COLLECTIONS).meta({ id: 'Collection' });

function perCollection<T extends z.ZodType>(item: (c: Collection) => T) {
  const shape = Object.fromEntries(COLLECTIONS.map((c) => [c, z.array(item(c)).optional()]));
  return z.object(shape as Record<Collection, z.ZodOptional<z.ZodArray<T>>>);
}

const whole = z
  .literal(true)
  .optional()
  .describe(
    'All of the workout or program is in this push: everything the device has under it. Brings back one whose content was erased, and takes the place of the copies the server holds of the exercises in a workout',
  );

/** A live row; one of a collection with a row a day carries its id as `data.day` too. */
const liveRow = (c: Collection) => {
  const row = z.object({
    id: rowIdOf(c),
    updated_at: instant,
    deleted: z.literal(false).default(false),
    data: ROW_DATA[c],
    ...((c === 'workouts' || c === 'programs') && { whole }),
  });
  if (!isDayKeyed(c)) return row;
  return row.refine((r) => (r.data as { day?: unknown }).day === r.id, {
    message: 'The id of a row a day is its day',
    path: ['data', 'day'],
  });
};

const pushRow = (c: Collection) =>
  z.union([
    z.object({ id: rowIdOf(c), updated_at: instant, deleted: z.literal(true) }),
    liveRow(c),
  ]);

/** A row of a collection as the server holds it; `data` is null for a deleted row. */
const syncedRow = (c: Collection) =>
  z.object({
    id: rowId,
    updated_at: instant,
    deleted: z.boolean(),
    data: ROW_DATA[c].nullable(),
  });

export const pushBody = z
  .object({
    rows: perCollection(pushRow).describe(
      'Rows by collection: each the whole row as it stands now, or `deleted: true`',
    ),
  })
  .meta({ id: 'PushRequest' });

const anyRow = z
  .object({
    id: rowId,
    updated_at: instant,
    deleted: z.boolean(),
    data: z.record(z.string(), z.unknown()).nullable(),
  })
  .meta({ id: 'SyncedRow' });

export const pushResponse = z
  .object({
    applied: z.number().int().describe('Rows taken as sent'),
    unchanged: z.number().int().describe('Rows the server already had so'),
    rejected: z
      .array(
        z.object({
          collection,
          id: rowId,
          reason: z.enum([
            'stale',
            'missing_parent',
            'has_newer_child',
            'adjusted',
            'managed_read_only',
            'erased',
          ]),
          current: anyRow.nullable().describe('The row the server holds; the device takes it'),
        }),
      )
      .describe('Rows not taken as sent; every other row sent is settled'),
    cursor: z.number().int().describe('The change counter after this push'),
  })
  .meta({ id: 'PushResponse' });

export const eraseBody = z
  .object({
    parts: z
      .array(z.enum(ERASED_PARTS))
      .min(1)
      .describe(
        '`history`: deleted workouts with their exercises and sets, and deleted progress baselines; `wellness`: deleted days, check-ins and Readiness answers; `everything`: both, and every other deleted row but the settings',
      ),
  })
  .meta({ id: 'EraseRequest' });

export const pullQuery = z.object({
  cursor: z.coerce
    .number()
    .int()
    .min(0)
    .default(0)
    .describe('The cursor of the last pull; 0 at first'),
  limit: z.coerce.number().int().min(1).max(10_000).default(500),
});

export const pullResponse = z
  .object({
    rows: perCollection(syncedRow),
    cursor: z.number().int().describe('Pass it to the next pull'),
    has_more: z.boolean().describe('Pull again right away with the new cursor'),
  })
  .meta({ id: 'PullResponse' });
