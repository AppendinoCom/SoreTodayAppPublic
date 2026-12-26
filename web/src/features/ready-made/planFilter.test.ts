import { describe, expect, it } from 'vitest';
import {
  bestFirst,
  criteriaOf,
  filterOf,
  NO_FILTER,
  queryOf,
  searchOf,
  toggled,
  without,
  type PlanFilter,
} from './planFilter';

const asked: PlanFilter = {
  query: 'upper',
  types: ['program', 'routines'],
  days: [3, 4],
  levels: ['beginner'],
  audience: 'women',
};
const address = '?q=upper&type=program,routines&days=3,4&level=beginner&audience=women';

describe('the filter in the address', () => {
  it('reads as it was written', () => {
    expect(searchOf(asked)).toBe(address);
    expect(filterOf(new URLSearchParams(address))).toEqual(asked);
    expect(searchOf(NO_FILTER)).toBe('');
    expect(filterOf(new URLSearchParams(''))).toEqual(NO_FILTER);
  });

  it('leaves out what it does not know and puts the rest in order', () => {
    const typed = new URLSearchParams(
      'q=%20bench%20&type=routines,diet,program&days=4,0,x,3&level=pro&audience=all',
    );
    expect(filterOf(typed)).toEqual({
      ...NO_FILTER,
      query: 'bench',
      types: ['program', 'routines'],
      days: [3, 4],
    });
  });

  it('asks the server only about what is set', () => {
    expect(queryOf({ ...NO_FILTER, days: [5], query: '  ' })).toEqual({ days: '5' });
  });
});

describe('the parts of a filter', () => {
  it('are named in the order of the page and can be let go one at a time', () => {
    expect(criteriaOf(asked)).toEqual(['query', 'type', 'days', 'level', 'audience']);
    expect(criteriaOf(NO_FILTER)).toEqual([]);
    for (const criterion of criteriaOf(asked))
      expect(criteriaOf(without(asked, criterion))).toEqual(
        criteriaOf(asked).filter((other) => other !== criterion),
      );
  });

  it('turn a value on and off', () => {
    expect(toggled([3], 4)).toEqual([3, 4]);
    expect(toggled([3, 4], 3)).toEqual([4]);
  });

  it('are offered to be left out by what that finds, the page order on a tie', () => {
    expect(
      bestFirst([
        { criterion: 'query', count: 2 },
        { criterion: 'type', count: 0 },
        { criterion: 'days', count: 7 },
        { criterion: 'level', count: 2 },
      ]).map(({ criterion }) => criterion),
    ).toEqual(['days', 'query', 'level']);
  });
});
