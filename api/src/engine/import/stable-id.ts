/** What the id of every imported workout begins with. */
export const IMPORTED_WORKOUT_PREFIX = 'import.';

const PRIME = 0x01000193;

function fnv1a(bytes: Iterable<number>, offset: number): string {
  let hash = offset;
  for (const byte of bytes) hash = Math.imul(hash ^ byte, PRIME) >>> 0;
  return hash.toString(16).padStart(8, '0');
}

/**
 * A short id that is the same every time for the same text: 16 hex digits of two FNV-1a hashes of
 * its UTF-8 bytes, as the app makes them (`app/lib/domain/import/stable_id.dart`). A file imported
 * in the app and on the web gives one workout, not two.
 */
export function stableIdOf(text: string): string {
  const bytes = new TextEncoder().encode(text);
  return fnv1a(bytes, 0x811c9dc5) + fnv1a(bytes.toReversed(), 0x050c5d1f);
}
