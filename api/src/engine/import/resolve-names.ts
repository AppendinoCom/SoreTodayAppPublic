import { matchKey } from '../library/exercise-matching.js';
import type { ForeignHistory, ForeignSet } from './foreign-history.js';
import { equipmentOfName, muscleOfCategory, type ForeignNameMatcher } from './foreign-names.js';
import { stableIdOf } from './stable-id.js';

/**
 * How a name of the file became an exercise: found in the library or among the lifter's own
 * (`matched`), chosen by the lifter in the preview (`picked`), or nothing fits and a new exercise
 * of the lifter's own is made (`created`). `app/lib/domain/import/foreign_exercises.dart`.
 */
export const NAME_ORIGINS = ['matched', 'picked', 'created'] as const;
export type NameOrigin = (typeof NAME_ORIGINS)[number];

/** One name of the file and the exercise it is taken in as. */
export interface ResolvedName {
  name: string;
  exerciseId: string;
  origin: NameOrigin;
  /** How many sets of the file are of it. */
  setCount: number;
}

/** An exercise of the lifter's own that the import makes. */
export interface NewExercise {
  id: string;
  name: string;
  primaryMuscles: string[];
  equipment: string[];
  inputMode: 'distance' | 'time' | null;
}

export interface ResolvedNames {
  /** Every name of the file, by the name. */
  byName: Map<string, ResolvedName>;
  newExercises: NewExercise[];
}

/** An exercise the lifter has. */
export interface KnownExercise {
  id: string;
  name: string;
  source: 'library' | 'program' | 'own';
  isArchived: boolean;
}

/** The same for every spelling of the name and in every import. */
export function importedExerciseId(name: string): string {
  return `own.import.${stableIdOf(matchKey(name) || name)}`;
}

const RANK: Readonly<Record<KnownExercise['source'], number>> = { own: 0, program: 1, library: 2 };

/**
 * The lifter's exercises by what their names have in common; of two with the same name their own
 * wins over a program's, a program's over the library's. Deleted ones do not count.
 */
function byNameKey(exercises: readonly KnownExercise[]): Map<string, KnownExercise> {
  const byKey = new Map<string, KnownExercise>();
  for (const exercise of exercises) {
    if (exercise.isArchived) continue;
    const key = matchKey(exercise.name);
    const known = byKey.get(key);
    if (key && (!known || RANK[exercise.source] < RANK[known.source])) byKey.set(key, exercise);
  }
  return byKey;
}

/** Everything the file has of one name. */
interface NameUse {
  category: string | null;
  sets: ForeignSet[];
}

/** The names in the order they come. */
function usesOf(history: ForeignHistory): Map<string, NameUse> {
  const uses = new Map<string, NameUse>();
  for (const { name, category, sets } of history.workouts.flatMap((w) => w.exercises)) {
    const use = uses.get(name) ?? { category: null, sets: [] };
    use.category ??= category;
    for (const set of sets) use.sets.push(set);
    uses.set(name, use);
  }
  return uses;
}

/** How the sets are logged: by distance when any has one, by time when all are only that. */
export function inputModeOf(sets: readonly ForeignSet[]): 'distance' | 'time' | null {
  if (sets.some((set) => set.meters !== null)) return 'distance';
  return sets.every((set) => (set.seconds ?? 0) > 0 && !set.reps) ? 'time' : null;
}

const newExercise = (id: string, name: string, use: NameUse): NewExercise => ({
  id,
  name,
  primaryMuscles: [muscleOfCategory(use.category)].filter((muscle) => muscle !== undefined),
  equipment: equipmentOfName(name),
  inputMode: inputModeOf(use.sets),
});

export interface NameSources {
  /** The library, whose entries carry the ids workouts name them by. */
  matcher: ForeignNameMatcher<{ id: string; name: string }>;
  /** The lifter's exercises. */
  existing: readonly KnownExercise[];
  /** Exercises the lifter chose for names of the file. */
  picked: ReadonlyMap<string, string>;
}

/**
 * Decides which exercise each name is: the one the lifter picked for it, otherwise one of their
 * own of the same name, then the library's, and when nothing fits a new one with what the file
 * says.
 */
export function resolveNames(history: ForeignHistory, sources: NameSources): ResolvedNames {
  const byKey = byNameKey(sources.existing);
  const existingIds = new Set(sources.existing.map(({ id }) => id));
  const byName = new Map<string, ResolvedName>();
  const created = new Map<string, NewExercise>();
  for (const [name, use] of usesOf(history)) {
    const take = (exerciseId: string, origin: NameOrigin) =>
      byName.set(name, { name, exerciseId, origin, setCount: use.sets.length });
    const picked = sources.picked.get(name);
    const known = byKey.get(matchKey(name)) ?? sources.matcher.match(name, history.format);
    const newId = importedExerciseId(name);
    if (picked !== undefined) take(picked, 'picked');
    else if (known) take(known.id, 'matched');
    else if (existingIds.has(newId)) take(newId, 'matched');
    else {
      take(newId, 'created');
      if (!created.has(newId)) created.set(newId, newExercise(newId, name, use));
    }
  }
  return { byName, newExercises: [...created.values()] };
}
