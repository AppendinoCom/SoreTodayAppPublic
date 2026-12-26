import { setImmediate } from 'node:timers/promises';
import { writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { IncomingRow } from '../../engine/sync/rows.js';
import type { HistoryImportRepository } from './history-import.repository.js';
import { changed, type RowsContext } from './history-rows.js';

/** Workouts written in one go: other requests are answered between two of them. */
export const WORKOUTS_AT_ONCE = 100;
export const NOTES_AT_ONCE = 1000;

/** The app's setting for where the lifter's history came from; "Get started" reads it. */
const HISTORY_SETTING = 'onboarding.history';

export function* chunksOf<T>(items: readonly T[], size: number): Generator<T[]> {
  for (let at = 0; at < items.length; at += size) yield items.slice(at, at + size);
}

/** Writes an import part by part inside one transaction. */
export const createPartWriter =
  (writer: RowWriter, trx: UserTransaction, userId: string) =>
  async (rows: IncomingRow[]): Promise<void> => {
    if (rows.length > 0) await writeThrough(writer, trx, userId, rows);
    await setImmediate();
  };

/** That the lifter's history was brought along. */
export async function broughtAlong(
  context: RowsContext & { repository: HistoryImportRepository },
  trx: UserTransaction,
): Promise<IncomingRow[]> {
  const stored = await context.repository.storedRows(trx, 'settings', [HISTORY_SETTING]);
  const answer = stored.get(HISTORY_SETTING);
  return changed(context, 'settings', HISTORY_SETTING, { value: 'imported' }, answer);
}
