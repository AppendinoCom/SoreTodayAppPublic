import { describe, expect, it } from 'vitest';
import type { ProgramDocument } from './model';
import { looksLikeDeload } from './lightWeek';
import { updateWeek, weeksOfBlock } from './program';
import { testProgram } from './testProgram';

const withWeeks = (weeks: ProgramDocument['weeks']): ProgramDocument => ({
  ...testProgram(),
  weeks: weeks ?? [],
});
const blocks = () =>
  withWeeks([{ label: 'Base' }, { label: 'Base', note: 'Hard' }, {}, { label: 'Base' }, {}]);
const labels = (program: ProgramDocument) => program.weeks?.map(({ label }) => label ?? null);

describe('a block of weeks', () => {
  it('is the weeks with the same name; a week without one stands alone', () => {
    expect(weeksOfBlock(blocks(), 2)).toEqual([1, 2, 4]);
    expect(weeksOfBlock(blocks(), 3)).toEqual([3]);
  });

  it('is renamed whole when asked, while a note and a kind stay with their week', () => {
    const change = { label: ' Build ', note: 'Easy', kind: 'intro' } as const;
    const all = updateWeek(blocks(), 1, { ...change, wholeBlock: true });
    expect(labels(all)).toEqual(['Build', 'Build', null, 'Build', null]);
    expect(all.weeks?.map(({ note }) => note ?? null)).toEqual(['Easy', 'Hard', null, null, null]);
    expect(all.weeks?.map(({ kind }) => kind ?? null)).toEqual(['intro', null, null, null, null]);
    expect(labels(updateWeek(blocks(), 1, change))).toEqual(['Build', 'Base', null, 'Base', null]);
  });
});

describe('a week that looks like a deload', () => {
  const light = { patches: { a: { sets: [{ x: 2, reps: '8', rir: 4 }] } } };

  it('has an exercise that is light and lighter than the week before', () => {
    const program = withWeeks([{}, light, light, {}]);
    expect([1, 2, 3, 4].map((week) => looksLikeDeload(program, week))).toEqual([
      ...[false, true, false, false],
    ]);
    const barely = { patches: { a: { sets: [{ x: 2, reps: '8', rir: 2 }] } } };
    expect(looksLikeDeload(withWeeks([{}, barely]), 2)).toBe(false);
  });

  it('is not asked about once it is said what the week is for', () => {
    const said = (week: object) => looksLikeDeload(withWeeks([{}, { ...light, ...week }]), 2);
    expect(said({ label: 'Deload' })).toBe(false);
    expect(said({ kind: 'deload' })).toBe(false);
    expect(said({ kind: 'normal' })).toBe(false);
    // Picked by the lifter, "normal" is kept, as in the app.
    const normal = updateWeek(withWeeks([{}, light]), 2, { kind: 'normal' });
    expect(normal.weeks?.[1]?.kind).toBe('normal');
  });
});
