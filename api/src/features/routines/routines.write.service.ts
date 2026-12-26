import {
  deletedRow,
  instantNow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { PlanLoadsReader } from '../../db/plan-loads.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { withFreshPercentOf } from '../../engine/plan/percent-slots.js';
import { isRecord, type JsonRecord } from '../../engine/plan/program-day.js';
import { ApiError } from '../../plugins/api-error.js';
import type { DecodedRow } from '../../model/decode.js';
import type { RoutineResource } from '../../model/resources.js';
import { ROW_DATA } from '../../model/rows.js';
import type { RoutinesRepository } from './routines.repository.js';
import { routineResourcesOf } from './routines.service.js';

/** A slot as a client sends it: the app's slot document, its id made by the server if left out. */
export type SlotInput = Record<string, unknown> & { id?: string | undefined };

export interface RoutineInput {
  id?: string | undefined;
  name: string;
  slots?: SlotInput[] | undefined;
  /** The routine's progression rule (`linear`, `double`, …); null or `none` for none. */
  progression?: string | null | undefined;
  /** The lifter's note on the routine; null or blank for none. */
  note?: string | null | undefined;
  effort?: 'on' | 'off' | null | undefined;
  /** The folder to file it in; none when left out or null. */
  folder_id?: string | null | undefined;
  /** The ready-made routine it is a copy of, taken over from the routine it was made from. */
  origin?: string | undefined;
}

export interface RoutineChange {
  name?: string | undefined;
  slots?: SlotInput[] | undefined;
  progression?: string | null | undefined;
  note?: string | null | undefined;
  effort?: 'on' | 'off' | null | undefined;
  sort_order?: number | undefined;
  /** Another folder, or null for none. */
  folder_id?: string | null | undefined;
}

export interface RoutineWritesService {
  create(userId: string, input: RoutineInput): Promise<RoutineResource>;
  change(userId: string, id: string, change: RoutineChange): Promise<RoutineResource | null>;
  remove(userId: string, id: string): Promise<boolean>;
}

export interface RoutineWritesDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: RoutinesRepository;
  now: () => Date;
  newId: () => string;
  /** Whether a live routine folder has this id. */
  folderExists: (trx: UserTransaction, id: string) => Promise<boolean>;
  planLoads: PlanLoadsReader;
}

/** Refuses a folder that is not there; passes null and absence through. */
async function checkFolder(
  deps: RoutineWritesDeps,
  trx: UserTransaction,
  folderId: string | null | undefined,
): Promise<void> {
  if (folderId == null || (await deps.folderExists(trx, folderId))) return;
  throw new ApiError(400, 'unknown_folder', 'No such routine folder');
}

/** The place after every routine of the lifter. */
const placeAfterAll = async (repository: RoutinesRepository, trx: UserTransaction) =>
  (await repository.list(trx)).reduce((max, { data }) => Math.max(max, data.sort_order + 1), 0);

/** Where the routine goes: where it is told to, last in another folder, else where it is. */
async function placeOf(
  repository: RoutinesRepository,
  trx: UserTransaction,
  { data }: DecodedRow<'routines'>,
  { sort_order: asked, folder_id: folder }: RoutineChange,
): Promise<number> {
  if (asked !== undefined) return asked;
  if (folder === undefined || folder === data.folder_id) return data.sort_order;
  return placeAfterAll(repository, trx);
}

const slotsOf = (document: JsonRecord): JsonRecord[] =>
  Array.isArray(document['slots']) ? document['slots'].filter(isRecord) : [];

/**
 * The routine document as the app writes it (`Routine.toJson`): no `slots` when empty, no
 * `progression` when there is none. Fields the server does not know are kept as they come.
 */
function routineDocument(
  base: Record<string, unknown>,
  change: {
    name?: string | undefined;
    slots?: SlotInput[] | undefined;
    progression?: string | null | undefined;
    note?: string | null | undefined;
    effort?: 'on' | 'off' | null | undefined;
  },
  newId: () => string,
): Record<string, unknown> {
  const document: Record<string, unknown> = { ...base };
  if (change.name !== undefined) document['name'] = change.name;
  if (change.slots !== undefined) {
    if (change.slots.length === 0) delete document['slots'];
    else
      document['slots'] = withFreshPercentOf(slotsOf(base), change.slots).map(
        ({ percentOf, ...slot }) => ({
          ...slot,
          id: slot.id ?? newId(),
          ...(typeof percentOf === 'string' && percentOf !== slot['exercise'] && { percentOf }),
        }),
      );
  }
  if (change.progression !== undefined) {
    if (change.progression === null || change.progression === 'none')
      delete document['progression'];
    else document['progression'] = change.progression;
  }
  if (change.note !== undefined) {
    const note = change.note?.trim() ?? '';
    if (note === '') delete document['note'];
    else document['note'] = note;
  }
  if (change.effort === null) delete document['effort'];
  else if (change.effort !== undefined) document['effort'] = change.effort;
  return document;
}

export function createRoutineWritesService(deps: RoutineWritesDeps): RoutineWritesService {
  const { scope, repository } = deps;
  return {
    create: (userId, input) =>
      scope(userId, async (trx) => {
        await checkFolder(deps, trx, input.folder_id);
        const at = instantNow(deps.now);
        const id = input.id ?? deps.newId();
        const last = await placeAfterAll(repository, trx);
        const base = { id, ...(input.origin !== undefined && { origin: input.origin }) };
        const document = routineDocument(base, input, deps.newId);
        const data = ROW_DATA.routines.parse({
          name: input.name,
          document,
          sort_order: last,
          created_at: at,
          edited_at: at,
          folder_id: input.folder_id ?? null,
        });
        await writeThrough(deps.writer, trx, userId, [liveRow('routines', id, at, data)]);
        const created = await repository.get(trx, id);
        if (created === null) throw new Error('A new routine was not stored');
        return (await routineResourcesOf(deps, trx, [created]))[0]!;
      }),
    change: (userId, id, change) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return null;
        await checkFolder(deps, trx, change.folder_id);
        const at = writeMoment(deps.now, row.updatedAt);
        const { name, slots, progression, note, effort } = change;
        const edits = [name, slots, progression, note, effort].some((part) => part !== undefined);
        const data = ROW_DATA.routines.parse({
          ...row.data,
          name: name ?? row.data.name,
          document: routineDocument(row.data.document, change, deps.newId),
          sort_order: await placeOf(repository, trx, row, change),
          folder_id: change.folder_id === undefined ? row.data.folder_id : change.folder_id,
          edited_at: edits ? at : row.data.edited_at,
        });
        await writeThrough(deps.writer, trx, userId, [liveRow('routines', id, at, data)]);
        const changed = await repository.get(trx, id);
        return changed === null ? null : (await routineResourcesOf(deps, trx, [changed]))[0]!;
      }),
    remove: (userId, id) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return false;
        await writeThrough(deps.writer, trx, userId, [
          deletedRow('routines', id, writeMoment(deps.now, row.updatedAt)),
        ]);
        return true;
      }),
  };
}
