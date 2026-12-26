import { describe, expect, it } from 'vitest';
import { addedLink, addedText, addLabel, ownedNote } from './addWords';

const program = { form: 'program', type: 'program', is_owned: false } as const;
const folder = { form: 'folder', type: 'routines', is_owned: false } as const;
const mine = { routines: 3, client: null, startsIt: false };

describe('adding a ready-made plan', () => {
  it('says on the button what the press does', () => {
    expect(addLabel(program, mine)).toBe('Add to my programs');
    expect(addLabel(program, { ...mine, startsIt: true })).toBe('Start program');
    expect(addLabel(folder, mine)).toBe('Add folder with 3 routines');
    expect(addLabel({ ...program, form: 'starter_routine', type: 'routines' }, mine)).toBe(
      'Add to my routines',
    );
    expect(addLabel(program, { ...mine, client: 'Eva', startsIt: true })).toBe(
      'Add to Eva’s programs',
    );
  });

  it('warns of a copy before a second one is made', () => {
    expect(ownedNote(folder, null)).toBeNull();
    const owned = { ...folder, is_owned: true };
    expect(addLabel(owned, mine)).toBe('Add another copy');
    expect(ownedNote(owned, null)).toBe(
      'You already have routines from this folder. Adding it again makes a copy and leaves yours as they are.',
    );
    expect(ownedNote({ ...owned, form: 'starter_routine' }, 'Eva')).toBe(
      'Eva already has this. Adding it again makes a copy and leaves theirs as it is.',
    );
    expect(ownedNote({ ...program, is_owned: true }, null)).toContain(
      'You already have this program.',
    );
  });

  it('says whether the program was started, and why not', () => {
    const [started, added] = [
      { outcome: 'started', program_id: 'p' },
      { outcome: 'added', program_id: 'p' },
    ] as const;
    const own = { client: null, followed: 'Full Body' };
    expect(addedText(started, 'Min-Max', own)).toBe('Min-Max is now your program.');
    expect(addedText(added, 'Min-Max', own)).toBe(
      'Min-Max added to your programs. You still follow Full Body, so this one is not started.',
    );
    expect(addedText(added, 'Min-Max', { client: 'Eva', followed: 'Full Body' })).toBe(
      'Min-Max added to Eva’s programs. Eva still follows Full Body, so this one is not started.',
    );
    expect(addedText({ outcome: 'added', program_id: null }, 'Push', own)).toBe(
      'Push added to your routines.',
    );
    expect(addedText({ outcome: 'already_owned', program_id: 'p' }, 'Min-Max', own)).toBe(
      'You already have this program.',
    );
  });

  it('links to what was added', () => {
    expect(addedLink({ program_id: 'p 1', routine_ids: [] })).toEqual({
      to: '/workouts/programs/p%201',
      label: 'Open program',
    });
    expect(addedLink({ program_id: null, routine_ids: ['r'] }).to).toBe('/workouts/routines/r');
    expect(addedLink({ program_id: null, routine_ids: ['r', 's'] })).toEqual({
      to: '/workouts/routines',
      label: 'Open routines',
    });
  });
});
