/**
 * Unsaved drafts of the editors, kept in this browser until they are saved or thrown away, so a
 * closed tab or a crash loses nothing. Nothing here is sent anywhere.
 */
export interface StoredDraft<T> {
  draft: T;
  /** When the saved row the draft started from was last changed; null for a new one. */
  base: string | null;
  /** When it was put away, ISO. */
  at: string;
}

type DraftStorage = Pick<Storage, 'getItem' | 'setItem' | 'removeItem' | 'key' | 'length'>;

const PREFIX = 'soretoday.draft.';
const KEPT_DAYS = 30;

/** A key made by {@link draftKey}; its group is the kind. */
export const DRAFT_KEY = /^soretoday\.draft\.[^.]+(?:\.[^.]+)??\.(program|routine)\./;

/** `owner` is the account (and the client a coach edits for) the draft belongs to. */
export const draftKey = (owner: string, kind: 'program' | 'routine', id: string): string =>
  `${PREFIX}${owner}.${kind}.${id}`;

export function readDraft<T>(storage: DraftStorage, key: string): StoredDraft<T> | null {
  try {
    const stored = JSON.parse(storage.getItem(key) ?? 'null') as StoredDraft<T> | null;
    return stored?.draft && typeof stored.at === 'string' ? stored : null;
  } catch {
    return null;
  }
}

/** Puts a draft away; a full or forbidden storage only means it is not kept. */
export function writeDraft<T>(storage: DraftStorage, key: string, stored: StoredDraft<T>): void {
  try {
    storage.setItem(key, JSON.stringify(stored));
  } catch {
    // The draft is still on the page; only the copy for later is missing.
  }
}

export function dropDraft(storage: DraftStorage, key: string): void {
  storage.removeItem(key);
}

function draftKeys(storage: DraftStorage): string[] {
  return Array.from({ length: storage.length }, (_, index) => storage.key(index)).filter(
    (key): key is string => key !== null && key.startsWith(PREFIX),
  );
}

/** Throws away every draft, for signing out of a shared computer. */
export function dropAllDrafts(storage: DraftStorage): void {
  for (const key of draftKeys(storage)) storage.removeItem(key);
}

/** Throws away drafts nobody came back to for a month. */
export function dropOldDrafts(storage: DraftStorage, now: Date): void {
  const oldest = now.getTime() - KEPT_DAYS * 24 * 60 * 60 * 1000;
  for (const key of draftKeys(storage)) {
    const at = Date.parse(readDraft(storage, key)?.at ?? '');
    if (Number.isNaN(at) || at < oldest) storage.removeItem(key);
  }
}
