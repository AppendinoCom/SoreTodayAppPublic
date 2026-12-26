import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

export type DayNoteRow = DecodedRow<'day_notes'>;

export interface DayNotesRepository {
  /** Live notes from `from` to `to` (both counted), by day and the moment they were written. */
  between(trx: UserTransaction, from: string, to: string): Promise<DayNoteRow[]>;
  get(trx: UserTransaction, id: string): Promise<DayNoteRow | null>;
}

export function createDayNotesRepository(): DayNotesRepository {
  const live = (trx: UserTransaction) =>
    trx.selectFrom('day_notes').selectAll().where('deleted_at', 'is', null);
  return {
    async between(trx, from, to) {
      const rows = await live(trx)
        .where('day', '>=', from)
        .where('day', '<=', to)
        .orderBy('day')
        .orderBy('written_at')
        .orderBy('id')
        .execute();
      return rows.map((row) => decodeRow('day_notes', row));
    },
    async get(trx, id) {
      const row = await live(trx).where('id', '=', id).executeTakeFirst();
      return row === undefined ? null : decodeRow('day_notes', row);
    },
  };
}
