import { readFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { z } from 'zod';
import {
  exerciseLinksOf,
  nameMatcher,
  NO_LINKS,
  type ExerciseLinks,
} from '../engine/library/exercise-links.js';
import { CARDIO_ENTRIES } from './cardio-entries.js';

/**
 * The exercise library the app bundles (`app/assets/library/exercises.json`). The server reads
 * names, muscles, equipment and steps from it, so the public API and the MCP server know library
 * exercises the lifter never changed. A library exercise's id among the lifter's exercises is
 * `lib.<library id>` (the app's `libraryIdPrefix`).
 */
export const LIBRARY_ID_PREFIX = 'lib.';

export const DEFAULT_LIBRARY_PATH = resolve(
  dirname(fileURLToPath(import.meta.url)),
  '../../../app/assets/library/exercises.json',
);

/** Beside the library: which of its exercises a name means, decided by hand. */
export const DEFAULT_LINKS_PATH = resolve(dirname(DEFAULT_LIBRARY_PATH), 'exercise_links.json');

export interface LibraryExercise {
  /** `lib.<library id>`. */
  id: string;
  libraryId: string;
  name: string;
  primaryMuscles: string[];
  secondaryMuscles: string[];
  equipment: string[];
  inputMode: string | null;
  /** How to do it, step by step. */
  instructions: string[];
}

export interface ExerciseLibrary {
  version: string;
  all: readonly LibraryExercise[];
  get(id: string): LibraryExercise | undefined;
  /** The library id of the exercise `name` means, without `lib.`; null when it is not sure. */
  idOfName(name: string): string | null;
}

const strings = z.array(z.string()).default([]);
const fileSchema = z.object({
  version: z.string(),
  exercises: z.array(
    z.object({
      id: z.string(),
      name: z.string(),
      muscles: strings,
      secondary: strings,
      equipment: strings,
      input: z.string().optional(),
      steps: strings,
    }),
  ),
});

export function libraryOf(json: unknown, links: ExerciseLinks = NO_LINKS): ExerciseLibrary {
  const file = fileSchema.parse(json);
  const all = file.exercises.map((entry): LibraryExercise => ({
    id: `${LIBRARY_ID_PREFIX}${entry.id}`,
    libraryId: entry.id,
    name: entry.name,
    primaryMuscles: entry.muscles,
    secondaryMuscles: entry.secondary,
    equipment: entry.equipment,
    inputMode: entry.input ?? null,
    instructions: entry.steps,
  }));
  const byId = new Map(all.map((exercise) => [exercise.id, exercise]));
  return {
    version: file.version,
    all,
    get: (id) => byId.get(id),
    idOfName: nameMatcher(all, links),
  };
}

/**
 * The library with the app's own cardio exercises it does not have (`withCardioEntries` in the
 * app), so a session of theirs has a name on the server before the lifter's phone sent one.
 */
function withCardioEntries(library: ExerciseLibrary): ExerciseLibrary {
  const added = CARDIO_ENTRIES.map(([libraryId, name, equipment]): LibraryExercise => ({
    id: `${LIBRARY_ID_PREFIX}${libraryId}`,
    libraryId,
    name,
    primaryMuscles: ['Cardio'],
    secondaryMuscles: [],
    equipment: [equipment],
    inputMode: 'distance',
    instructions: [],
  })).filter((entry) => library.get(entry.id) === undefined);
  const byId = new Map(added.map((entry) => [entry.id, entry]));
  return {
    ...library,
    all: [...library.all, ...added],
    get: (id) => library.get(id) ?? byId.get(id),
  };
}

export const EMPTY_LIBRARY: ExerciseLibrary = libraryOf({ version: 'none', exercises: [] });

/** Reads the names decided by hand; without them names are matched by their words only. */
async function readLinks(path: string, warn: (message: string) => void): Promise<ExerciseLinks> {
  try {
    return exerciseLinksOf(JSON.parse(await readFile(path, 'utf8')));
  } catch (error) {
    warn(`Exercise links not loaded from ${path}: ${String(error)}`);
    return NO_LINKS;
  }
}

/** Reads the library; a missing or broken file gives an empty one and a warning, not a crash. */
export async function loadExerciseLibrary(
  path: string = DEFAULT_LIBRARY_PATH,
  warn: (message: string) => void = () => undefined,
): Promise<ExerciseLibrary> {
  try {
    const json: unknown = JSON.parse(await readFile(path, 'utf8'));
    return withCardioEntries(libraryOf(json, await readLinks(DEFAULT_LINKS_PATH, warn)));
  } catch (error) {
    warn(`Exercise library not loaded from ${path}: ${String(error)}`);
    return EMPTY_LIBRARY;
  }
}
