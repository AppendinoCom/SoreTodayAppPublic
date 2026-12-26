import { isRecord, programDays, type JsonRecord } from '../plan/program-day.js';

/**
 * A folder of routines of the catalogue made the lifter's own (`routine_folder_copy.dart` of the
 * app). Everything in it has a new id, so one added again stands next to the first and changes
 * nothing of it.
 */

export type CopiedRoutine = JsonRecord & { id: string; name: string };

export interface FolderCopy {
  folder: { id: string; name: string };
  routines: CopiedRoutine[];
}

const text = (value: unknown): string => (typeof value === 'string' ? value : '');
const records = (value: unknown): JsonRecord[] =>
  Array.isArray(value) ? value.filter(isRecord) : [];
const byId = (value: unknown) => new Map(records(value).map((each) => [each['id'], each]));

/** `name`, or `name (2)` and so on where it is taken. */
export function unusedName(name: string, taken: readonly string[]): string {
  const names = new Set(taken.map((each) => each.trim().toLowerCase()));
  let free = name;
  for (let number = 2; names.has(free.toLowerCase()); number++) free = `${name} (${number})`;
  return free;
}

/**
 * The slot saying itself all that the folder says about it. A routine has no program to look
 * things up in, and an exercise keeps the note and the substitutions of whoever brought it first,
 * so the slot carries its own; and nothing else would explain its technique, so the note does.
 */
function selfContained(
  slot: JsonRecord,
  exercise: JsonRecord | undefined,
  technique: JsonRecord | undefined,
  id: string,
): JsonRecord {
  const explained = [technique?.['name'], technique?.['description']].filter(
    (part) => part !== undefined,
  );
  const note = [text(slot['note'] ?? exercise?.['note']), explained.join(': ')]
    .filter((part) => part !== '')
    .join('\n\n');
  return { ...slot, id, note, subs: slot['subs'] ?? exercise?.['subs'] ?? [] };
}

function copyOf(source: JsonRecord, day: JsonRecord, newId: () => string): CopiedRoutine {
  const exercises = byId(source['exercises']);
  const techniques = byId(source['techniques']);
  const id = newId();
  return {
    ...day,
    id,
    name: text(day['name']),
    origin: source['id'],
    slots: records(day['slots']).map((slot) =>
      selfContained(
        slot,
        exercises.get(slot['exercise']),
        techniques.get(slot['technique']),
        newId(),
      ),
    ),
  };
}

/** The whole folder; its name gets a number where one of `folderNames` has it already. */
export function copyOfRoutineFolder(
  source: JsonRecord,
  folderNames: readonly string[],
  newId: () => string,
): FolderCopy {
  return {
    folder: { id: newId(), name: unusedName(text(source['name']), folderNames) },
    routines: programDays(source).map((day) => copyOf(source, day, newId)),
  };
}

/**
 * One routine of the folder, null for a day it does not have. Away from its folder a name like
 * `Full Body #1` says little, so the note starts with the folder's name.
 */
export function copyOfFolderRoutine(
  source: JsonRecord,
  dayId: string,
  routineNames: readonly string[],
  newId: () => string,
): CopiedRoutine | null {
  const day = programDays(source).find((each) => each['id'] === dayId);
  if (day === undefined) return null;
  const copy = copyOf(source, day, newId);
  const note = [text(source['name']), day['note']].filter((part) => part !== undefined);
  return { ...copy, name: unusedName(copy.name, routineNames), note: note.join('\n') };
}

/** The exercises a routine plans and offers instead, out of those of the source. */
export function exercisesOfRoutine(routine: JsonRecord, source: JsonRecord): JsonRecord[] {
  const ids = new Set(
    records(routine['slots']).flatMap((slot) => [
      slot['exercise'],
      ...(Array.isArray(slot['subs']) ? (slot['subs'] as unknown[]) : []),
    ]),
  );
  return records(source['exercises']).filter((exercise) => ids.has(exercise['id']));
}
