import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow, type DecodedRow } from '../../model/decode.js';

type Folder = DecodedRow<'routine_folders'>;

export interface RoutineFoldersRepository {
  /** Live folders in the lifter's order. */
  list(trx: UserTransaction): Promise<Folder[]>;
  get(trx: UserTransaction, id: string): Promise<Folder | null>;
  /** The live routines filed in a folder, in their order. */
  routinesIn(trx: UserTransaction, folderId: string): Promise<DecodedRow<'routines'>[]>;
  /** The place after every live routine. */
  nextRoutinePlace(trx: UserTransaction): Promise<number>;
}

export function createRoutineFoldersRepository(): RoutineFoldersRepository {
  const live = (trx: UserTransaction) =>
    trx.selectFrom('routine_folders').selectAll().where('deleted_at', 'is', null);
  return {
    async list(trx) {
      const rows = await live(trx).orderBy('sort_order').orderBy('id').execute();
      return rows.map((row) => decodeRow('routine_folders', row));
    },
    async get(trx, id) {
      const row = await live(trx).where('id', '=', id).executeTakeFirst();
      return row === undefined ? null : decodeRow('routine_folders', row);
    },
    async routinesIn(trx, folderId) {
      const rows = await trx
        .selectFrom('routines')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('folder_id', '=', folderId)
        .orderBy('sort_order')
        .orderBy('id')
        .execute();
      return rows.map((row) => decodeRow('routines', row));
    },
    async nextRoutinePlace(trx) {
      const last = await trx
        .selectFrom('routines')
        .select(({ fn }) => fn.max('sort_order').as('place'))
        .where('deleted_at', 'is', null)
        .executeTakeFirst();
      return Number(last?.place ?? -1) + 1;
    },
  };
}
