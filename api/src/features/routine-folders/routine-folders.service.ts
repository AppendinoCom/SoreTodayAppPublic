import {
  deletedRow,
  instantNow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { flat } from '../../model/resources.js';
import { ROW_DATA } from '../../model/rows.js';
import type { RoutineFoldersRepository } from './routine-folders.repository.js';

/** A folder as the API shows it, with the ids of its live routines in their order. */
export type RoutineFolderView = ReturnType<typeof flat<'routine_folders'>> & {
  routine_ids: string[];
};

export interface RoutineFolderInput {
  id?: string | undefined;
  name: string;
}

export interface RoutineFolderChange {
  name?: string | undefined;
  sort_order?: number | undefined;
}

export interface RoutineFoldersService {
  list(userId: string): Promise<RoutineFolderView[]>;
  get(userId: string, id: string): Promise<RoutineFolderView | null>;
  /** A new folder after the others; `null` when the id is taken by a live folder. */
  create(userId: string, input: RoutineFolderInput): Promise<RoutineFolderView | null>;
  change(
    userId: string,
    id: string,
    change: RoutineFolderChange,
  ): Promise<RoutineFolderView | null>;
  /** Deletes a folder; its routines stay, in no folder. */
  remove(userId: string, id: string): Promise<boolean>;
}

export interface RoutineFoldersDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: RoutineFoldersRepository;
  now: () => Date;
  newId: () => string;
}

export function createRoutineFoldersService(deps: RoutineFoldersDeps): RoutineFoldersService {
  const { scope, repository } = deps;
  const view = async (trx: UserTransaction, id: string): Promise<RoutineFolderView | null> => {
    const row = await repository.get(trx, id);
    if (row === null) return null;
    const routines = await repository.routinesIn(trx, id);
    return { ...flat(row), routine_ids: routines.map((routine) => routine.id) };
  };
  return {
    list: (userId) =>
      scope(userId, async (trx) => {
        const views: RoutineFolderView[] = [];
        for (const row of await repository.list(trx)) {
          const routines = await repository.routinesIn(trx, row.id);
          views.push({ ...flat(row), routine_ids: routines.map((routine) => routine.id) });
        }
        return views;
      }),
    get: (userId, id) => scope(userId, (trx) => view(trx, id)),
    create: (userId, input) => scope(userId, (trx) => createFolder(deps, trx, userId, input, view)),
    change: (userId, id, change) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return null;
        const at = writeMoment(deps.now, row.updatedAt);
        const data = ROW_DATA.routine_folders.parse({
          ...row.data,
          name: change.name ?? row.data.name,
          sort_order: change.sort_order ?? row.data.sort_order,
          edited_at: change.name !== undefined ? at : row.data.edited_at,
        });
        await writeThrough(deps.writer, trx, userId, [liveRow('routine_folders', id, at, data)]);
        return view(trx, id);
      }),
    remove: (userId, id) => scope(userId, (trx) => removeFolder(deps, trx, userId, id)),
  };
}

type FolderView = (trx: UserTransaction, id: string) => Promise<RoutineFolderView | null>;

async function createFolder(
  deps: RoutineFoldersDeps,
  trx: UserTransaction,
  userId: string,
  input: RoutineFolderInput,
  view: FolderView,
): Promise<RoutineFolderView | null> {
  const id = input.id ?? deps.newId();
  if ((await deps.repository.get(trx, id)) !== null) return null;
  const at = instantNow(deps.now);
  const next = (await deps.repository.list(trx)).reduce(
    (max, folder) => Math.max(max, folder.data.sort_order + 1),
    0,
  );
  const data = ROW_DATA.routine_folders.parse({
    name: input.name,
    sort_order: next,
    created_at: at,
    edited_at: at,
  });
  await writeThrough(deps.writer, trx, userId, [liveRow('routine_folders', id, at, data)]);
  const created = await view(trx, id);
  if (created === null) throw new Error('A new routine folder was not stored');
  return created;
}

/** The folder goes; its routines stay, in no folder and after the others, all in one batch. */
async function removeFolder(
  deps: RoutineFoldersDeps,
  trx: UserTransaction,
  userId: string,
  id: string,
): Promise<boolean> {
  const row = await deps.repository.get(trx, id);
  if (row === null) return false;
  const routines = await deps.repository.routinesIn(trx, id);
  const at = writeMoment(deps.now, row.updatedAt, ...routines.map((r) => r.updatedAt));
  const place = await deps.repository.nextRoutinePlace(trx);
  await writeThrough(deps.writer, trx, userId, [
    ...routines.map((routine, index) =>
      liveRow('routines', routine.id, at, {
        ...routine.data,
        folder_id: null,
        sort_order: place + index,
      }),
    ),
    deletedRow('routine_folders', id, at),
  ]);
  return true;
}
