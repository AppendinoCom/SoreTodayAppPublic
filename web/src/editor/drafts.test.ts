import { describe, expect, it } from 'vitest';
import { edited, emptyHistory, isDirty, loaded, redone, savedAs, undone } from './draftHistory';
import {
  draftKey,
  dropAllDrafts,
  dropDraft,
  dropOldDrafts,
  readDraft,
  writeDraft,
} from '../lib/draftStore';

describe('steps back and forward', () => {
  const start = loaded({ name: 'A' });

  it('are named and go both ways', () => {
    const two = edited(edited(start, { name: 'B' }, 'rename to B'), { name: 'C' }, 'rename to C');
    expect(isDirty(two)).toBe(true);
    const back = undone(two);
    expect(back.draft).toEqual({ name: 'B' });
    expect(back.past.at(-1)?.label).toBe('rename to B');
    expect(back.future.at(-1)?.label).toBe('rename to C');
    expect(redone(back).draft).toEqual({ name: 'C' });
    expect(isDirty(undone(back))).toBe(false);
    expect(edited(back, { name: 'D' }, 'rename to D').future).toEqual([]);
  });

  it('take letters typed into one field as one step', () => {
    const typed = ['Al', 'Ale', 'Alex'].reduce(
      (history, name) => edited(history, { name }, 'rename', 'name'),
      start,
    );
    expect(undone(typed).draft).toEqual({ name: 'A' });
    const again = edited(undone(typed), { name: 'Z' }, 'rename', 'name');
    expect(again.past).toHaveLength(1);
  });

  it('make no step of a change that changes nothing', () => {
    expect(edited(start, { name: 'A' }, 'rename')).toBe(start);
    expect(edited(emptyHistory<object>(), {}, 'x').draft).toBeNull();
    expect(undone(start)).toBe(start);
    expect(redone(start)).toBe(start);
  });

  it('keep what was typed while saving, and the steps before it', () => {
    const sent = { name: 'B ' };
    const saving = edited(start, sent, 'rename');
    const calm = savedAs(saving, sent, { name: 'B' });
    expect(calm.draft).toEqual({ name: 'B' });
    expect(isDirty(calm)).toBe(false);
    expect(undone(calm).draft).toEqual({ name: 'A' });
    const busy = savedAs(edited(saving, { name: 'BC' }, 'rename'), sent, { name: 'B' });
    expect(busy.draft).toEqual({ name: 'BC' });
    expect(isDirty(busy)).toBe(true);
  });
});

function memory(): Storage {
  const items = new Map<string, string>();
  return {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
    key: (index) => [...items.keys()][index] ?? null,
    clear: () => items.clear(),
    get length() {
      return items.size;
    },
  };
}

describe('drafts kept in the browser', () => {
  const key = draftKey('user', 'program', 'p');
  const stored = { draft: { name: 'B' }, base: null, at: '2026-12-22T10:00:00.000Z' };

  it('come back until they are saved or thrown away', () => {
    const storage = memory();
    writeDraft(storage, key, stored);
    expect(readDraft(storage, key)).toEqual(stored);
    expect(readDraft(storage, draftKey('other', 'program', 'p'))).toBeNull();
    dropDraft(storage, key);
    expect(readDraft(storage, key)).toBeNull();
    storage.setItem(key, 'not json');
    expect(readDraft(storage, key)).toBeNull();
  });

  it('go with signing out and after a month, nothing else does', () => {
    const storage = memory();
    storage.setItem('theme', 'dark');
    writeDraft(storage, key, stored);
    dropOldDrafts(storage, new Date('2027-01-10T00:00:00Z'));
    expect(readDraft(storage, key)).not.toBeNull();
    dropOldDrafts(storage, new Date('2027-02-10T00:00:00Z'));
    expect(readDraft(storage, key)).toBeNull();
    writeDraft(storage, key, stored);
    dropAllDrafts(storage);
    expect(storage.length).toBe(1);
  });

  it('are only missing when the browser keeps nothing', () => {
    const full = {
      ...memory(),
      setItem: () => {
        throw new Error('quota');
      },
    };
    expect(() => writeDraft(full, key, stored)).not.toThrow();
  });
});
