import { describe, expect, it } from 'vitest';
import { pageOfChanges } from './paging.js';
import { descentsOf } from './collections.js';

describe('pageOfChanges', () => {
  it('moves the cursor to the head when everything fits', () => {
    const page = pageOfChanges([[{ seq: 3 }], [{ seq: 1 }]], 10, 7);
    expect(page).toEqual({ rows: [{ seq: 1 }, { seq: 3 }], cursor: 7, hasMore: false });
  });

  it('sees more waiting when one collection alone fills the page', () => {
    const page = pageOfChanges([[{ seq: 1 }, { seq: 2 }, { seq: 3 }], []], 2, 9);
    expect(page).toEqual({ rows: [{ seq: 1 }, { seq: 2 }], cursor: 2, hasMore: true });
  });

  it('cuts at the limit over all collections and resumes after the last row', () => {
    const page = pageOfChanges(
      [
        [{ seq: 1 }, { seq: 4 }],
        [{ seq: 2 }, { seq: 3 }],
      ],
      3,
      9,
    );
    expect(page).toEqual({ rows: [{ seq: 1 }, { seq: 2 }, { seq: 3 }], cursor: 3, hasMore: true });
  });

  it('ends a page between erased workouts and what came after them', () => {
    const gone = (seq: number) => ({ seq, erased: true, deleted: true });
    const lists = [[{ seq: 1 }, gone(2), gone(3)], [{ seq: 4 }]];
    const page = pageOfChanges(lists, 10, 9);
    expect(page).toEqual({ rows: [{ seq: 1 }, gone(2), gone(3)], cursor: 3, hasMore: true });
    expect(pageOfChanges([[gone(2)]], 10, 9)).toMatchObject({ cursor: 9, hasMore: false });
  });
});

describe('descentsOf', () => {
  it('lists every line of descent below a collection', () => {
    expect(descentsOf('workouts')).toEqual([
      ['workout_exercises'],
      ['workout_exercises', 'logged_sets'],
    ]);
    expect(descentsOf('logged_sets')).toEqual([]);
  });
});
