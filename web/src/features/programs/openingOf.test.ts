import { describe, expect, it } from 'vitest';
import type { ProgramDocument } from '../../editor/model';
import { openingOf } from './useProgramEditor';

const program = (weeks: number) =>
  ({
    id: 'p',
    name: 'Split',
    days: [
      { id: 'd1', name: 'Upper' },
      { id: 'd2', name: 'Lower' },
    ],
    ...(weeks > 0 && { weeks: Array.from({ length: weeks }, () => ({})) }),
  }) as unknown as ProgramDocument;
const open = (weeks: number, query: string) =>
  openingOf(program(weeks), new URLSearchParams(query));

describe('where the program editor opens', () => {
  it('opens the week and day of the address', () => {
    expect(open(12, 'week=6&day=d2')).toMatchObject({ scope: 6, dayId: 'd2', slotId: null });
  });

  it('opens the exercise a finding of the plan check is about', () => {
    expect(open(12, 'week=6&day=d2&slot=s3')).toEqual({ scope: 6, dayId: 'd2', slotId: 's3' });
  });

  it('falls back to the first week and day', () => {
    expect(open(12, '')).toMatchObject({ scope: 1, dayId: 'd1' });
    expect(open(4, 'week=9&day=gone')).toMatchObject({ scope: 1, dayId: 'd1' });
    expect(open(0, 'week=2')).toMatchObject({ scope: 'all', dayId: 'd1' });
  });
});
