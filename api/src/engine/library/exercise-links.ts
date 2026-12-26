import { LibraryMatcher, matchKey } from './exercise-matching.js';

/**
 * What was decided by hand about names (`app/assets/library/exercise_links.json`,
 * `app/lib/domain/library/exercise_names.dart`), by their `matchKey`: the library id each is, null
 * where none fits.
 */
export type ExerciseLinks = ReadonlyMap<string, string | null>;

export const NO_LINKS: ExerciseLinks = new Map();

export function exerciseLinksOf(json: unknown): ExerciseLinks {
  if (typeof json !== 'object' || json === null) return NO_LINKS;
  return new Map(
    Object.entries(json as Record<string, unknown>).map(([name, link]) => {
      const id = typeof link === 'object' && link !== null ? (link as { is?: unknown }).is : link;
      return [matchKey(name), typeof id === 'string' ? id : null];
    }),
  );
}

/**
 * Finds the library id a name means, as the app does: first what was decided by hand, where "none
 * fits" ends the search, then the same words. Null when it is not sure.
 */
export function nameMatcher(
  entries: readonly { libraryId: string; name: string }[],
  links: ExerciseLinks,
): (name: string) => string | null {
  const matcher = new LibraryMatcher(entries);
  const known = new Set(entries.map(({ libraryId }) => libraryId));
  return (name) => {
    const decided = links.get(matchKey(name));
    if (decided === undefined) return matcher.match(name)?.libraryId ?? null;
    return decided !== null && known.has(decided) ? decided : null;
  };
}
