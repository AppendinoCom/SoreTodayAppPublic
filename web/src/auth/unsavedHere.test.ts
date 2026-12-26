import { describe, expect, it } from 'vitest';
import { draftKey, writeDraft } from '../lib/draftStore';
import { lostLines, unsavedHere, waitingLine } from './unsavedHere';

function browser(rows: Record<string, unknown> = {}) {
  const map = new Map(Object.entries(rows).map(([key, row]) => [key, JSON.stringify(row)]));
  return {
    getItem: (key: string) => map.get(key) ?? null,
    setItem: (key: string, value: string) => void map.set(key, value),
    removeItem: (key: string) => void map.delete(key),
    key: (at: number) => [...map.keys()][at] ?? null,
    get length() {
      return map.size;
    },
  };
}

describe('what signing out would lose', () => {
  it('is nothing in a browser that only keeps copies and settings', () => {
    const storage = browser({ 'soretoday.kept.me.workout.4': {}, 'soretoday.sound': 'on' });
    const unsaved = unsavedHere(storage, 'me', false);
    expect(lostLines(unsaved)).toEqual([]);
    expect(waitingLine(unsaved)).toBeNull();
  });

  it('is every draft, of the lifter and of their clients', () => {
    const storage = browser();
    const draft = { draft: {}, base: null, at: '2026-12-24T08:00:00Z' };
    writeDraft(storage, draftKey('me', 'program', 'p.routine.1'), draft);
    writeDraft(storage, draftKey('me', 'routine', 'r1'), draft);
    writeDraft(storage, draftKey('me.client', 'routine', 'r2'), draft);
    expect(lostLines(unsavedHere(storage, 'me', true))).toEqual([
      'Unsaved changes of 1 program and 2 routines',
    ]);
  });

  it('is the open page and the sets that were not ticked', () => {
    const storage = browser({ 'soretoday.live.me.w1.typed': { 'e1|0': { load: '80' } } });
    expect(lostLines(unsavedHere(storage, 'me', true))).toEqual([
      'What you changed on this page and did not save',
      'Numbers typed into your workout and not ticked',
    ]);
  });

  it('is not what waits for the server, which stays for the next sign-in', () => {
    const storage = browser({
      'soretoday.live.me.w1.changes': [{ id: '1' }, { id: '2' }],
      'soretoday.live.other.w2.changes': [{ id: '3' }],
    });
    const unsaved = unsavedHere(storage, 'me', false);
    expect(lostLines(unsaved)).toEqual([]);
    expect(waitingLine(unsaved)).toContain('2 changes of your workout have not reached');
  });
});
