import { describe, expect, it } from 'vitest';
import { sortRows } from './sorting';

describe('sorting the rows of a table', () => {
  const rows = [
    { name: 'Row', max: 80 },
    { name: 'Plank', max: null },
    { name: 'Bench', max: 100 },
    { name: 'Curl', max: 80 },
  ];
  const names = (sorted: typeof rows) => sorted.map((row) => row.name);

  it('puts rows without the value last both ways', () => {
    expect(names(sortRows(rows, (row) => row.max, true))).toEqual([
      'Bench',
      'Row',
      'Curl',
      'Plank',
    ]);
    expect(names(sortRows(rows, (row) => row.max, false))).toEqual([
      'Row',
      'Curl',
      'Bench',
      'Plank',
    ]);
  });

  it('sorts words by the alphabet', () => {
    expect(names(sortRows(rows, (row) => row.name, false))).toEqual([
      'Bench',
      'Curl',
      'Plank',
      'Row',
    ]);
  });
});
