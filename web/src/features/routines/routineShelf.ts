import type { Routine, RoutineFolder } from '../../api/types';
import { copyName } from '../../lib/format';
import { cloneJson } from '../../lib/json';

/** The routines as the app shelves them: every folder, an empty one too, then those in none. */
export interface RoutineShelf {
  folders: { folder: RoutineFolder; routines: Routine[] }[];
  unfiled: Routine[];
}

export function shelfOf(routines: Routine[], folders: RoutineFolder[]): RoutineShelf {
  const known = new Set(folders.map((folder) => folder.id));
  return {
    folders: folders.map((folder) => ({
      folder,
      routines: routines.filter((routine) => routine.folder_id === folder.id),
    })),
    // A folder deleted on another device lets its routines go.
    unfiled: routines.filter(({ folder_id: id }) => !id || !known.has(id)),
  };
}

/**
 * What makes a copy of a routine, as in the app: the plan with slots of its own, its note and where
 * it came from, in no folder.
 */
export function copyOfRoutine(routine: Routine, newId: () => string) {
  const { slots, progression, effort, note, origin } = routine.document as Routine['document'] & {
    progression?: string;
  };
  return {
    name: copyName(routine.name),
    slots: (slots ?? []).map((slot) => ({ ...cloneJson(slot), id: newId() })),
    ...(progression && { progression }),
    ...(effort && { effort }),
    ...(note && { note }),
    ...(origin && { origin }),
  };
}

const COLLAPSED = 'soretoday.routineFolders.collapsed';

/** The folders closed in this browser; the app keeps its own on each phone. */
export function readCollapsed(storage: Pick<Storage, 'getItem'>): ReadonlySet<string> {
  try {
    const ids: unknown = JSON.parse(storage.getItem(COLLAPSED) ?? '[]');
    return new Set(Array.isArray(ids) ? ids.filter((id) => typeof id === 'string') : []);
  } catch {
    return new Set();
  }
}

export function writeCollapsed(
  storage: Pick<Storage, 'setItem'>,
  collapsed: ReadonlySet<string>,
): void {
  try {
    storage.setItem(COLLAPSED, JSON.stringify([...collapsed].sort()));
  } catch {
    // Storage full or blocked: the folder closes for this visit only.
  }
}
