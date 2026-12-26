import { useMemo, useState } from 'react';
import {
  edited,
  emptyHistory,
  isDirty,
  loaded,
  redone,
  savedAs,
  undone,
  type History,
} from './draftHistory';

export interface DraftHistory<T> {
  draft: T | null;
  saved: T | null;
  dirty: boolean;
  /** What Undo and Redo would take back or do again; null when there is nothing. */
  undoLabel: string | null;
  redoLabel: string | null;
  load: (value: T) => void;
  /** Changes the draft; changes in a row with the same `key` are taken back together. */
  edit: (next: T, label: string, key?: string) => void;
  undo: () => void;
  redo: () => void;
  markSaved: (sent: T, stored: T) => void;
}

/** A local draft with a saved snapshot, named undo and redo and a dirty flag. */
export function useDraftHistory<T>(): DraftHistory<T> {
  const [history, setHistory] = useState<History<T>>(emptyHistory);
  const actions = useMemo(
    () => ({
      load: (value: T) => setHistory(loaded(value)),
      edit: (next: T, label: string, key?: string) =>
        setHistory((now) => edited(now, next, label, key ?? null)),
      undo: () => setHistory(undone),
      redo: () => setHistory(redone),
      markSaved: (sent: T, stored: T) => setHistory((now) => savedAs(now, sent, stored)),
    }),
    [],
  );
  const dirty = useMemo(() => isDirty(history), [history]);
  return {
    draft: history.draft,
    saved: history.saved,
    dirty,
    undoLabel: history.past.at(-1)?.label ?? null,
    redoLabel: history.future.at(-1)?.label ?? null,
    ...actions,
  };
}
