import { describe, expect, it } from 'vitest';
import { changedProgram, newProgramDocument, programOutline } from './program-document.js';

const counting = () => {
  let at = 0;
  return () => `new-${(at += 1)}`;
};
const bench = { id: 's1', exercise: 'lib.bench-press', sets: [{ x: 3, reps: '8' }] };
const document = {
  id: 'p1',
  name: 'PPL',
  effort: 'on',
  origin: 'catalog-1',
  days: [
    { id: 'push', name: 'Push', progression: 'linear', slots: [bench] },
    { id: 'pull', name: 'Pull', slots: [] },
  ],
  weeks: [{ label: 'Week 1', patches: { s1: { sets: [{ x: 2 }] } } }, { label: 'Week 2' }],
};

describe('a new program', () => {
  it('gets an id for itself and for every day and exercise without one', () => {
    const made = newProgramDocument(
      { name: 'PPL', days: [{ name: 'Push', slots: [bench, { exercise: 'lib.dip' }] }] },
      counting(),
    );
    expect(made).toMatchObject({ id: 'new-1', name: 'PPL', weeks: [] });
    expect(programOutline(made).days[0]?.slots.map(({ id }) => id)).toEqual(['s1', 'new-3']);
    expect(made).not.toHaveProperty('effort');
  });
});

describe('a change of a program', () => {
  it('leaves everything it does not name', () => {
    expect(changedProgram(document, { name: 'PPL B' })).toEqual({ ...document, name: 'PPL B' });
  });

  it('replaces the exercises of a day, adds a new day and takes one out', () => {
    const changed = changedProgram(
      document,
      {
        days: [
          { id: 'push', name: 'Push', slots: [{ exercise: 'lib.dip' }] },
          { name: 'Legs', slots: [] },
        ],
        remove_days: ['pull'],
      },
      counting(),
    );
    expect(changed['days']).toEqual([
      expect.objectContaining({
        ...{ id: 'push', progression: 'linear' },
        slots: [{ exercise: 'lib.dip', id: 'new-2' }],
      }),
      expect.objectContaining({ id: 'new-1', name: 'Legs' }),
    ]);
  });

  it('changes one week by its slots and adds weeks after the last', () => {
    const changed = changedProgram(document, {
      weeks: [{ week: 1, kind: 'deload', patches: { s2: { sets: [] }, s1: null } }],
      add_weeks: [{ label: 'Week 3' }],
    });
    expect(changed['weeks']).toEqual([
      { label: 'Week 1', kind: 'deload', patches: { s2: { sets: [] } } },
      { label: 'Week 2' },
      { label: 'Week 3' },
    ]);
    expect(document.weeks[0]).toHaveProperty('patches.s1');
  });

  it('follows the setting of the lifter again when the effort is taken off', () => {
    expect(changedProgram(document, { effort: null })).not.toHaveProperty('effort');
  });

  it('says what the program does not have instead of guessing', () => {
    expect(() => changedProgram(document, { remove_days: ['arms'] })).toThrow('no day "arms"');
    expect(() => changedProgram(document, { weeks: [{ week: 9 }] })).toThrow('has 2 weeks');
  });
});
