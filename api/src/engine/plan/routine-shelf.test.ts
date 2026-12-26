import { describe, expect, it } from 'vitest';
import { arrangedShelf, type Shelf } from './routine-shelf.js';

const shelf = (folder_ids: string[], ...routines: [string, string | null][]): Shelf => ({
  folder_ids,
  routines: routines.map(([id, folder_id]) => ({ id, folder_id })),
});

describe('arranging the routines', () => {
  const now = shelf(['push', 'pull'], ['bench', 'push'], ['row', 'pull'], ['squat', null]);

  it('takes the order asked for, folder by folder and the unfiled last', () => {
    const asked = shelf(['pull', 'push'], ['squat', null], ['bench', 'pull'], ['row', 'pull']);
    expect(arrangedShelf(now, asked)).toEqual(
      shelf(['pull', 'push'], ['bench', 'pull'], ['row', 'pull'], ['squat', null]),
    );
  });

  it('passes over what is gone and keeps what was left out', () => {
    const asked = shelf(['gone', 'pull'], ['row', 'gone'], ['lost', null], ['row', 'push']);
    expect(arrangedShelf(now, asked)).toEqual(
      shelf(['pull', 'push'], ['bench', 'push'], ['row', null], ['squat', null]),
    );
  });
});
