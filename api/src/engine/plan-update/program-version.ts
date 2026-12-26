const numbersOf = (version: string | null): number[] =>
  [...(version ?? '').matchAll(/\d+/g)].map(([digits]) => Number(digits));

/**
 * Whether a version of a program is newer than another. Versions are dates (`2026-12-22`) or
 * numbers (`1.10`): their numbers are compared from the left. A program without a version is older
 * than one with one (the app's `isNewerVersion`).
 */
export function isNewerVersion(version: string | null, than: string | null): boolean {
  const [mine, other] = [numbersOf(version), numbersOf(than)];
  const at = mine.findIndex((number, index) => number !== other[index]);
  return at >= 0 && (at >= other.length || mine[at]! > other[at]!);
}
