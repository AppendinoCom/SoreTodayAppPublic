import { setImmediate } from 'node:timers/promises';
import {
  deletedRow,
  writeMoment,
  writeThrough,
  type DeletedEraser,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { COACHED_PLAN, COLLECTIONS, PARENTS } from '../../engine/sync/collections.js';
import { READINESS_PLAN_PREFIX } from '../../engine/wellness/readiness-plan.js';
import type { DataDeletionRepository, LiveRow } from './data-deletion.repository.js';
import type { DataDeletion, HistoryDeletion, WellnessDeletion } from './data-deletion.schemas.js';

/** Rows deleted in one go: other requests are answered between two of them. */
const ROWS_AT_ONCE = 500;

export interface DataDeletionDeps {
  scope: UserScope;
  writer: RowWriter;
  eraser: DeletedEraser;
  repository: DataDeletionRepository;
  isManaged: (userId: string) => Promise<boolean>;
  now: () => Date;
}

/** The rows that go with "everything". What hangs under a deleted row goes with it. */
const OF_THEIR_OWN = COLLECTIONS.filter(
  (collection) => PARENTS[collection] === undefined && collection !== 'settings',
);

/** A coach's plan stays, and with it the exercises it is made of. */
const OF_A_CLIENT = OF_THEIR_OWN.filter(
  (collection) => !COACHED_PLAN.has(collection) && collection !== 'exercises',
);

/**
 * Deletes a part of the lifter's data the way the app's settings do (`data_reset_service.dart`,
 * `DeleteWellnessRow`), all of it or none. The rows go through the sync rules, so every other
 * device drops them with its next sync. Then the server erases what they held, also of what was
 * deleted one by one before; only the marks for the other devices stay.
 */
export interface DataDeletionService {
  /**
   * Every workout with its sets, and the progress baselines that point into the log. Programs,
   * exercises, notes and settings stay. The sets of a deleted workout go with it on each device.
   */
  history(userId: string): Promise<HistoryDeletion>;
  /** Every night, day value and check-in, and what the lifter answered to a day's Readiness. */
  wellness(userId: string): Promise<WellnessDeletion>;
  /**
   * All the lifter has but their settings and the account itself. The plan a coach manages is the
   * coach's to delete, so it stays with its exercises.
   */
  everything(userId: string): Promise<DataDeletion>;
}

export function createDataDeletionService(deps: DataDeletionDeps): DataDeletionService {
  const { scope, writer, eraser, repository, now } = deps;
  const remove = async (trx: UserTransaction, userId: string, rows: readonly LiveRow[]) => {
    for (let at = 0; at < rows.length; at += ROWS_AT_ONCE) {
      const part = rows.slice(at, at + ROWS_AT_ONCE);
      const gone = part.map(({ collection, id, updatedAt }) =>
        deletedRow(collection, id, writeMoment(now, updatedAt)),
      );
      await writeThrough(writer, trx, userId, gone);
      await setImmediate();
    }
    return rows.length;
  };
  return {
    history: (userId) =>
      scope(userId, async (trx) => {
        const workouts = await repository.live(trx, 'workouts');
        const baselines = await repository.live(trx, 'progress_resets');
        const deleted = {
          deleted_workouts: await remove(trx, userId, workouts),
          deleted_baselines: await remove(trx, userId, baselines),
        };
        await eraser(trx, userId, ['history']);
        return deleted;
      }),
    wellness: (userId) =>
      scope(userId, async (trx) => {
        const answers = await repository.live(trx, 'settings', READINESS_PLAN_PREFIX);
        const days = await repository.live(trx, 'wellness_days');
        const checkIns = await repository.live(trx, 'wellness_check_ins');
        await remove(trx, userId, answers);
        const deleted = {
          deleted_days: await remove(trx, userId, days),
          deleted_check_ins: await remove(trx, userId, checkIns),
        };
        await eraser(trx, userId, ['wellness']);
        return deleted;
      }),
    async everything(userId) {
      const isManaged = await deps.isManaged(userId);
      return scope(userId, async (trx) => {
        const rows = await repository.live(trx, 'settings', READINESS_PLAN_PREFIX);
        for (const collection of isManaged ? OF_A_CLIENT : OF_THEIR_OWN)
          rows.push(...(await repository.live(trx, collection)));
        const deleted_rows = await remove(trx, userId, rows);
        await eraser(trx, userId, ['everything']);
        return { deleted_rows, kept_coach_plan: isManaged };
      });
    },
  };
}
