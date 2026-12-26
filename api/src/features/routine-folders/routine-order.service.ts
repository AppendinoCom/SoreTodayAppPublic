import { liveRow, writeMoment, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { arrangedShelf, type Shelf } from '../../engine/plan/routine-shelf.js';
import type { DecodedRow } from '../../model/decode.js';
import type { RoutineFoldersRepository } from './routine-folders.repository.js';

export interface RoutineOrderService {
  /** Puts the folders and the routines in the order given; answers with the whole shelf. */
  arrange(userId: string, order: Shelf): Promise<Shelf>;
}

export interface RoutineOrderDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: RoutineFoldersRepository;
  /** Live routines in the lifter's order. */
  routines: (trx: UserTransaction) => Promise<DecodedRow<'routines'>[]>;
  now: () => Date;
}

export function createRoutineOrderService(deps: RoutineOrderDeps): RoutineOrderService {
  return {
    arrange: (userId, order) =>
      deps.scope(userId, async (trx) => {
        const folders = await deps.repository.list(trx);
        const routines = await deps.routines(trx);
        const shelf = arrangedShelf(
          {
            folder_ids: folders.map(({ id }) => id),
            routines: routines.map(({ id, data }) => ({ id, folder_id: data.folder_id })),
          },
          order,
        );
        const at = writeMoment(deps.now, ...[...folders, ...routines].map((r) => r.updatedAt));
        // Only the rows whose place changes are written, as the app does: the rest stays synced.
        const movedFolders = folders.flatMap(({ id, data }) => {
          const place = shelf.folder_ids.indexOf(id);
          return place === data.sort_order
            ? []
            : [liveRow('routine_folders', id, at, { ...data, sort_order: place })];
        });
        const movedRoutines = routines.flatMap(({ id, data }) => {
          const place = shelf.routines.findIndex((routine) => routine.id === id);
          const { folder_id } = shelf.routines[place]!;
          return place === data.sort_order && folder_id === data.folder_id
            ? []
            : [liveRow('routines', id, at, { ...data, sort_order: place, folder_id })];
        });
        const rows = [...movedFolders, ...movedRoutines];
        if (rows.length > 0) await writeThrough(deps.writer, trx, userId, rows);
        return shelf;
      }),
  };
}
