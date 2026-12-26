import type { components } from '../../api/generated/schema';
import type { RoutineShelf } from './routineShelf';

/** The folders and the routines in their order, as the API takes it. */
export type ShelfOrder = components['schemas']['RoutineShelf'];

export const orderOf = ({ folders, unfiled }: RoutineShelf): ShelfOrder => ({
  folder_ids: folders.map(({ folder }) => folder.id),
  routines: [
    ...folders.flatMap(({ folder, routines }) =>
      routines.map(({ id }) => ({ id, folder_id: folder.id })),
    ),
    ...unfiled.map(({ id }) => ({ id, folder_id: null })),
  ],
});

/** `items` with `item` in front of the one `isNext` finds, or last. */
function placed<T>(items: readonly T[], item: T, isNext: (other: T) => boolean): T[] {
  const at = items.findIndex(isNext);
  return at < 0 ? [...items, item] : [...items.slice(0, at), item, ...items.slice(at)];
}

/** The routine in `folderId` in front of the routine `before`; last in the folder without one. */
export function withRoutineAt(
  order: ShelfOrder,
  id: string,
  folderId: string | null,
  before: string | null,
): ShelfOrder {
  if (before === id) return order;
  const rest = order.routines.filter((routine) => routine.id !== id);
  const routine = { id, folder_id: folderId };
  if (before !== null)
    return { ...order, routines: placed(rest, routine, (other) => other.id === before) };
  const inFolder = rest.filter((other) => other.folder_id === folderId);
  const others = rest.filter((other) => other.folder_id !== folderId);
  return { ...order, routines: [...others, ...inFolder, routine] };
}

/** The folder in front of the folder `before`, its routines with it; last without one. */
export function withFolderAt(order: ShelfOrder, id: string, before: string | null): ShelfOrder {
  if (before === id) return order;
  const rest = order.folder_ids.filter((other) => other !== id);
  return { ...order, folder_ids: placed(rest, id, (other) => other === before) };
}

/** The neighbour to go in front of so that `ids[at]` moves by one place; undefined at the end. */
function neighbour(ids: readonly string[], id: string, by: -1 | 1): string | null | undefined {
  const to = ids.indexOf(id) + by;
  if (to < 0 || to >= ids.length) return undefined;
  return by === -1 ? ids[to]! : (ids[to + 1] ?? null);
}

/** The routine one place up or down among those of its folder; undefined where it cannot go. */
export function withRoutineMoved(
  order: ShelfOrder,
  id: string,
  by: -1 | 1,
): ShelfOrder | undefined {
  const folderId = order.routines.find((routine) => routine.id === id)?.folder_id ?? null;
  const before = neighbour(idsIn(order, folderId), id, by);
  return before === undefined ? undefined : withRoutineAt(order, id, folderId, before);
}

export function withFolderMoved(order: ShelfOrder, id: string, by: -1 | 1): ShelfOrder | undefined {
  const before = neighbour(order.folder_ids, id, by);
  return before === undefined ? undefined : withFolderAt(order, id, before);
}

export interface Dragged {
  kind: 'routine' | 'folder';
  id: string;
}

/** On which side of a row something is dropped, or into the folder whose heading it is. */
export type DropEdge = 'before' | 'after' | 'into';

/** What comes after `id` in `ids`; null for the last one. */
const following = (ids: readonly string[], id: string): string | null =>
  ids[ids.indexOf(id) + 1] ?? null;

const idsIn = ({ routines }: ShelfOrder, folderId: string | null): string[] =>
  routines.flatMap(({ id, folder_id }) => (folder_id === folderId ? [id] : []));

/** A routine dropped beside the routine `id` of `folderId` joins it there. */
export function droppedOnRoutine(
  order: ShelfOrder,
  dragged: Dragged,
  id: string,
  folderId: string | null,
  edge: DropEdge,
): ShelfOrder {
  if (dragged.kind !== 'routine' || dragged.id === id) return order;
  const before = edge === 'before' ? id : following(idsIn(order, folderId), id);
  return withRoutineAt(order, dragged.id, folderId, before);
}

/**
 * On the heading of a folder, or of the routines in none (null): a routine goes first in it, a
 * folder goes beside it.
 */
export function droppedOnHeading(
  order: ShelfOrder,
  dragged: Dragged,
  folderId: string | null,
  edge: DropEdge,
): ShelfOrder {
  if (dragged.kind === 'routine')
    return withRoutineAt(order, dragged.id, folderId, idsIn(order, folderId)[0] ?? null);
  if (folderId === null || dragged.id === folderId) return order;
  const before = edge === 'before' ? folderId : following(order.folder_ids, folderId);
  return withFolderAt(order, dragged.id, before);
}

/** What the pages show at once, before the server has answered: the lists in the new order. */
export function arranged<
  R extends { id: string; folder_id?: string | null },
  F extends { id: string },
>(
  { routines, folders }: { routines: readonly R[]; folders: readonly F[] },
  order: ShelfOrder,
): { routines: R[]; folders: F[] } {
  const routineOf = new Map(routines.map((routine) => [routine.id, routine]));
  const folderOf = new Map(folders.map((folder) => [folder.id, folder]));
  return {
    routines: order.routines.flatMap(({ id, folder_id }) => {
      const routine = routineOf.get(id);
      return routine ? [{ ...routine, folder_id }] : [];
    }),
    folders: order.folder_ids.flatMap((id) => folderOf.get(id) ?? []),
  };
}
