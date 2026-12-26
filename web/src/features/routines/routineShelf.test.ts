import { describe, expect, it } from 'vitest';
import type { Routine, RoutineFolder } from '../../api/types';
import { copyOfRoutine, readCollapsed, shelfOf, writeCollapsed } from './routineShelf';

const routine = (id: string, folder_id: string | null, document = {}) =>
  ({ id, name: id, folder_id, document: { id, name: id, ...document } }) as unknown as Routine;
const folder = (id: string) => ({ id, name: id }) as RoutineFolder;

describe('the shelf of routines', () => {
  it('shows a folder without routines, and those of a folder that is gone in none', () => {
    const [push, pull, legs] = [
      routine('push', 'a'),
      routine('pull', 'gone'),
      routine('legs', null),
    ];
    expect(shelfOf([push, pull, legs], [folder('a'), folder('empty')])).toEqual({
      folders: [
        { folder: folder('a'), routines: [push] },
        { folder: folder('empty'), routines: [] },
      ],
      unfiled: [pull, legs],
    });
    expect(shelfOf([], [folder('new')]).folders).toHaveLength(1);
  });
});

describe('a copy of a routine', () => {
  it('has slots of its own and keeps the plan, its note and its origin, not the folder', () => {
    let next = 0;
    const source = routine('push', 'a', {
      slots: [
        { id: 's1', exercise: 'bench', superset: 'A', sets: [{ reps: '8', rir: 1 }] },
        { id: 's2', exercise: 'dip', superset: 'A' },
      ],
      progression: 'double',
      effort: 'off',
      note: 'Slow',
      origin: 'full-body-1',
    });
    expect(copyOfRoutine(source, () => `n${++next}`)).toEqual({
      name: 'push (copy)',
      slots: [
        { id: 'n1', exercise: 'bench', superset: 'A', sets: [{ reps: '8', rir: 1 }] },
        { id: 'n2', exercise: 'dip', superset: 'A' },
      ],
      progression: 'double',
      effort: 'off',
      note: 'Slow',
      origin: 'full-body-1',
    });
    expect(copyOfRoutine(routine('bare', null), () => 'n')).toEqual({
      name: 'bare (copy)',
      slots: [],
    });
  });
});

describe('closed folders', () => {
  it('are kept, and odd or blocked storage closes none', () => {
    const kept = new Map<string, string>();
    const storage = {
      getItem: (key: string) => kept.get(key) ?? null,
      setItem: (key: string, value: string) => void kept.set(key, value),
    };
    expect(readCollapsed(storage).size).toBe(0);
    writeCollapsed(storage, new Set(['b', 'a']));
    expect([...readCollapsed(storage)]).toEqual(['a', 'b']);
    expect(readCollapsed({ getItem: () => '{oops' }).size).toBe(0);
    const blocked = {
      setItem: () => {
        throw new Error('full');
      },
    };
    expect(() => writeCollapsed(blocked, new Set(['a']))).not.toThrow();
  });
});
