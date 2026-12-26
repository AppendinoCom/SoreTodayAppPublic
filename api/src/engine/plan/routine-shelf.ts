/** A routine and the folder it is filed in; null for none. */
export interface FiledRoutine {
  id: string;
  folder_id: string | null;
}

/** The folders in their order and every routine in its order, as the app's `RoutineShelf`. */
export interface Shelf {
  folder_ids: string[];
  routines: FiledRoutine[];
}

const unique = <T>(items: readonly T[], idOf: (item: T) => string): T[] => {
  const seen = new Set<string>();
  return items.filter((item) => !seen.has(idOf(item)) && seen.add(idOf(item)));
};

/**
 * The shelf as asked for, made of what is really on it: what was deleted meanwhile is passed over,
 * what the request leaves out stays after the rest in its present order. Routines go folder by
 * folder, those in none last; a folder that is not there holds none.
 */
export function arrangedShelf(now: Shelf, asked: Shelf): Shelf {
  const folders = new Set(now.folder_ids);
  const routines = new Set(now.routines.map(({ id }) => id));
  const folder_ids = unique(
    [...asked.folder_ids, ...now.folder_ids].filter((id) => folders.has(id)),
    (id) => id,
  );
  const filed = unique(
    [...asked.routines, ...now.routines].filter(({ id }) => routines.has(id)),
    ({ id }) => id,
  ).map(({ id, folder_id }) => ({
    id,
    folder_id: folder_id !== null && folders.has(folder_id) ? folder_id : null,
  }));
  return {
    folder_ids,
    routines: [...folder_ids, null].flatMap((folder) =>
      filed.filter(({ folder_id }) => folder_id === folder),
    ),
  };
}
