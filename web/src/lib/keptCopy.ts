/** Copies of server answers kept in this browser, for what has to open without the server. */

const PREFIX = 'soretoday.kept.';

type CopyStorage = Pick<Storage, 'getItem' | 'setItem' | 'removeItem'>;

export const keptKey = (owner: string, what: string): string => `${PREFIX}${owner}.${what}`;

export function readCopy<T extends object>(storage: CopyStorage, key: string): T | null {
  try {
    const stored = JSON.parse(storage.getItem(key) ?? 'null') as unknown;
    return stored !== null && typeof stored === 'object' ? (stored as T) : null;
  } catch {
    return null;
  }
}

export function writeCopy(storage: CopyStorage, key: string, value: object | null): void {
  try {
    if (value === null) storage.removeItem(key);
    else storage.setItem(key, JSON.stringify(value));
  } catch {
    // No room or no storage: only a reload without the server misses it.
  }
}

/** Throws every copy away, for signing out of a shared computer. */
export function dropCopies(storage: Pick<Storage, 'key' | 'length' | 'removeItem'>): void {
  const keys = Array.from({ length: storage.length }, (_, at) => storage.key(at));
  for (const key of keys) if (key?.startsWith(PREFIX)) storage.removeItem(key);
}
