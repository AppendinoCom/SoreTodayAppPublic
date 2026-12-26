import type { UserTransaction } from '../../db/user-scope.js';
import type { ExerciseLibrary, LibraryExercise } from '../../library/exercise-library.js';
import type { DecodedRow } from '../../model/decode.js';
import { rankByWish, type ExerciseWish } from '../../engine/library/exercise-finder.js';
import { videoStillOf } from '../../engine/media/video-still.js';
import type { ExercisesRepository } from './exercises.repository.js';

/** An exercise as search, history and statistics see it: the lifter's own row or the library's. */
export interface CatalogEntry {
  id: string;
  name: string;
  primary_muscles: string[];
  secondary_muscles: string[];
  equipment: string[];
  source: 'library' | 'program' | 'own';
  is_archived: boolean;
  /** How its sets are recorded: numeric, text, time; null is weight and reps. */
  input_mode: string | null;
  /** The library exercise it is or is paired with, without `lib.`. */
  library_id: string | null;
  note: string | null;
  video_url: string | null;
  substitution_ids: string[];
}

/** A catalog entry with what is shown of it, for picking and planning exercises. */
export interface PicturedEntry extends CatalogEntry {
  /**
   * The library exercise whose movement it shows: the one it is or is paired with, otherwise the
   * one its name means. That match is for the picture only and stored nowhere.
   */
  movement_id: string | null;
  thumbnail_url: string | null;
  image_url: null;
  animation_url: null;
  similar_exercise: null;
}

/** Pictures /v1 once had; it keeps their fields (ENGINEERING_STANDARDS 5). */
const NO_PICTURES = { image_url: null, animation_url: null, similar_exercise: null };

/** What to look for: words of the name, a muscle, equipment, or several of them at once. */
export interface ExerciseSearch extends ExerciseWish {
  words?: string | undefined;
}

export interface ExerciseCatalog {
  /** The exercises with these ids that the lifter has or the library knows. */
  facts(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, CatalogEntry>>;
  /**
   * Exercises whose name holds every word asked for and that fit the muscle and the equipment;
   * best matches of the name first, without words those made for the equipment.
   */
  search(trx: UserTransaction, wanted: ExerciseSearch, limit: number): Promise<CatalogEntry[]>;
  /** The lifter's exercises over the bundled library, for showing names and picking exercises. */
  all(trx: UserTransaction): Promise<PicturedEntry[]>;
}

const fromRow = ({ id, data }: DecodedRow<'exercises'>): CatalogEntry => ({
  id,
  name: data.name,
  primary_muscles: data.primary_muscles,
  secondary_muscles: data.secondary_muscles,
  equipment: data.equipment,
  source: data.source,
  is_archived: data.is_archived,
  input_mode: data.input_mode,
  library_id: data.library_id,
  note: data.note,
  video_url: data.video_url,
  substitution_ids: data.substitution_ids,
});

const fromLibrary = (entry: LibraryExercise): CatalogEntry => ({
  id: entry.id,
  name: entry.name,
  primary_muscles: entry.primaryMuscles,
  secondary_muscles: entry.secondaryMuscles,
  equipment: entry.equipment,
  source: 'library',
  is_archived: false,
  input_mode: entry.inputMode,
  library_id: entry.libraryId,
  note: null,
  video_url: null,
  substitution_ids: [],
});

function rank(entry: CatalogEntry, query: string): number {
  const name = entry.name.toLowerCase();
  const closeness = name === query ? 0 : name.startsWith(query) ? 1 : 2;
  return closeness * 2 + (entry.source === 'library' ? 1 : 0);
}

/** The entries whose name holds every word of the query, or whose id it is, the closest first. */
function byName(entries: readonly CatalogEntry[], query: string): CatalogEntry[] {
  const q = query.trim().toLowerCase();
  const words = q.split(/\s+/).filter((word) => word !== '');
  return entries
    .filter((e) => e.id.toLowerCase() === q || words.every((w) => e.name.toLowerCase().includes(w)))
    .sort(
      (a, b) =>
        rank(a, q) - rank(b, q) || a.name.length - b.name.length || a.name.localeCompare(b.name),
    );
}

/** The lifter's exercises over the bundled library: a row of the lifter wins over the library's. */
export function createExerciseCatalog(
  repository: ExercisesRepository,
  library: ExerciseLibrary,
): ExerciseCatalog {
  async function catalogOf(trx: UserTransaction): Promise<CatalogEntry[]> {
    const own = (await repository.list(trx)).map(fromRow);
    const taken = new Set(own.map((entry) => entry.id));
    return [...own, ...library.all.filter((entry) => !taken.has(entry.id)).map(fromLibrary)];
  }

  return {
    async facts(trx, ids) {
      const found = new Map<string, CatalogEntry>();
      for (const id of ids) {
        const entry = library.get(id);
        if (entry !== undefined) found.set(id, fromLibrary(entry));
      }
      for (const row of await repository.byIds(trx, [...new Set(ids)]))
        found.set(row.id, fromRow(row));
      return found;
    },
    async search(trx, { words, ...wish }, limit) {
      const fitting = rankByWish(
        (await catalogOf(trx)).filter((e) => !e.is_archived),
        wish,
      );
      return (words === undefined ? fitting : byName(fitting, words)).slice(0, limit);
    },
    async all(trx) {
      return (await catalogOf(trx)).map((entry) => ({
        ...entry,
        ...NO_PICTURES,
        movement_id: entry.library_id ?? library.idOfName(entry.name),
        thumbnail_url: videoStillOf(entry.video_url),
      }));
    },
  };
}
