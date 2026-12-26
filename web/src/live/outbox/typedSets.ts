/**
 * What was typed into the sets and not ticked, as text, by row. It is kept in this browser with
 * the workout, so a reload in the middle of it loses nothing.
 */

export interface TypedSet {
  load?: string;
  count?: string;
  time?: string;
  distance?: string;
  effort?: string;
}

export type TypedSetMap = Readonly<Record<string, TypedSet>>;

type TypedStorage = Pick<Storage, 'getItem' | 'setItem' | 'removeItem'>;

/** The keys of everything this browser keeps of the workouts being trained. */
export const LIVE_PREFIX = 'soretoday.live.';
export const TYPED = '.typed';
export const CHANGES = '.changes';

/** Throws away what was typed, for signing out of a shared computer; unsent sets are kept. */
export function dropTypedSets(storage: Pick<Storage, 'key' | 'length' | 'removeItem'>): void {
  const keys = Array.from({ length: storage.length }, (_, at) => storage.key(at));
  for (const key of keys)
    if (key?.startsWith(LIVE_PREFIX) && key.endsWith(TYPED)) storage.removeItem(key);
}

export class TypedSets {
  private rows: TypedSetMap;
  private readonly listeners = new Set<() => void>();

  constructor(
    private readonly storage: TypedStorage,
    private readonly key: string,
  ) {
    this.rows = this.read();
  }

  private read(): TypedSetMap {
    try {
      const stored = JSON.parse(this.storage.getItem(this.key) ?? '{}') as unknown;
      return stored !== null && typeof stored === 'object' ? (stored as TypedSetMap) : {};
    } catch {
      return {};
    }
  }

  readonly snapshot = (): TypedSetMap => this.rows;

  readonly subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
  };

  /** Keeps what the row holds now; null when it holds nothing of its own. */
  put(row: string, typed: TypedSet | null): void {
    const { [row]: before, ...others } = this.rows;
    if (typed === null && before === undefined) return;
    this.rows = typed === null ? others : { ...others, [row]: typed };
    try {
      if (Object.keys(this.rows).length === 0) this.storage.removeItem(this.key);
      else this.storage.setItem(this.key, JSON.stringify(this.rows));
    } catch {
      // The page still has it; only the copy for a reload is missing.
    }
    for (const listener of this.listeners) listener();
  }

  /** Forgets the rows of one exercise, or all of them. */
  forget(exerciseKey?: string): void {
    for (const row of Object.keys(this.rows))
      if (exerciseKey === undefined || row.startsWith(`${exerciseKey}|`)) this.put(row, null);
  }
}
