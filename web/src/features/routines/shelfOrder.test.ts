import { describe, expect, it } from 'vitest';
import {
  arranged,
  droppedOnHeading,
  droppedOnRoutine,
  withFolderAt,
  withFolderMoved,
  withRoutineAt,
  withRoutineMoved,
  type ShelfOrder,
} from './shelfOrder';

const order: ShelfOrder = {
  folder_ids: ['push', 'pull'],
  routines: [
    { id: 'bench', folder_id: 'push' },
    { id: 'dips', folder_id: 'push' },
    { id: 'rows', folder_id: 'pull' },
    { id: 'legs', folder_id: null },
  ],
};
const inFolder = (given: ShelfOrder | undefined, folder: string | null) =>
  given?.routines.flatMap(({ id, folder_id }) => (folder_id === folder ? [id] : []));

describe('moving routines', () => {
  it('drops one in front of another, also of another folder', () => {
    const moved = withRoutineAt(order, 'legs', 'push', 'dips');
    expect(inFolder(moved, 'push')).toEqual(['bench', 'legs', 'dips']);
    expect(inFolder(moved, null)).toEqual([]);
    expect(withRoutineAt(order, 'dips', 'push', 'dips')).toBe(order);
  });

  it('goes last without a routine to be in front of', () => {
    expect(inFolder(withRoutineAt(order, 'bench', 'pull', null), 'pull')).toEqual([
      'rows',
      'bench',
    ]);
    expect(inFolder(withRoutineAt(order, 'bench', 'push', null), 'push')).toEqual([
      'dips',
      'bench',
    ]);
  });

  it('moves by one place inside its folder and stops at its ends', () => {
    expect(inFolder(withRoutineMoved(order, 'dips', -1), 'push')).toEqual(['dips', 'bench']);
    expect(inFolder(withRoutineMoved(order, 'bench', 1), 'push')).toEqual(['dips', 'bench']);
    expect(withRoutineMoved(order, 'bench', -1)).toBeUndefined();
    expect(withRoutineMoved(order, 'legs', 1)).toBeUndefined();
  });
});

describe('moving folders', () => {
  it('takes the routines along', () => {
    expect(withFolderAt(order, 'pull', 'push').folder_ids).toEqual(['pull', 'push']);
    expect(withFolderAt(order, 'push', null).folder_ids).toEqual(['pull', 'push']);
    expect(withFolderMoved(order, 'push', 1)?.routines).toBe(order.routines);
    expect(withFolderMoved(order, 'pull', 1)).toBeUndefined();
  });
});

describe('dropping', () => {
  const routine = (id: string) => ({ kind: 'routine', id }) as const;
  const folder = (id: string) => ({ kind: 'folder', id }) as const;

  it('puts a routine beside the one it is dropped on, or first under a heading', () => {
    const after = droppedOnRoutine(order, routine('legs'), 'bench', 'push', 'after');
    expect(inFolder(after, 'push')).toEqual(['bench', 'legs', 'dips']);
    const last = droppedOnRoutine(order, routine('legs'), 'dips', 'push', 'after');
    expect(inFolder(last, 'push')).toEqual(['bench', 'dips', 'legs']);
    const first = droppedOnHeading(order, routine('legs'), 'pull', 'into');
    expect(inFolder(first, 'pull')).toEqual(['legs', 'rows']);
    expect(inFolder(droppedOnHeading(order, routine('rows'), null, 'into'), null)).toEqual([
      'rows',
      'legs',
    ]);
  });

  it('puts a folder beside another, never among the routines', () => {
    expect(droppedOnHeading(order, folder('push'), 'pull', 'after').folder_ids).toEqual([
      'pull',
      'push',
    ]);
    expect(droppedOnHeading(order, folder('push'), null, 'before')).toBe(order);
    expect(droppedOnRoutine(order, folder('push'), 'rows', 'pull', 'before')).toBe(order);
  });
});

describe('the lists in a new order', () => {
  it('shows them as they will be, without what is no longer there', () => {
    const routines = ['legs', 'bench'].map((id) => ({ id, folder_id: null as string | null }));
    expect(arranged({ routines, folders: [{ id: 'pull' }] }, order)).toEqual({
      routines: [
        { id: 'bench', folder_id: 'push' },
        { id: 'legs', folder_id: null },
      ],
      folders: [{ id: 'pull' }],
    });
  });
});
