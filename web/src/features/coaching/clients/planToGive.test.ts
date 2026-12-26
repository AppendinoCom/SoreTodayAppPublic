import { describe, expect, it } from 'vitest';
import type { Program, Routine, RoutineFolder } from '../../../api/types';
import { choiceIn, foldersToGive, giftOf, gotText, NO_CHOICE, NO_PLANS } from './planToGive';

const plans = {
  programs: [{ id: 'p', name: 'Base' }] as Program[],
  routines: [
    { id: 'a', name: 'Push', folder_id: 'f' },
    { id: 'b', name: 'Pull', folder_id: 'f' },
    { id: 'c', name: 'Arms', folder_id: null },
  ] as Routine[],
  folders: [
    { id: 'empty', name: 'Old' },
    { id: 'f', name: 'Push Pull' },
  ] as RoutineFolder[],
};

describe('a plan a coach gives', () => {
  it('may be a folder that has routines', () => {
    expect(foldersToGive(plans)).toEqual([{ value: 'f', label: 'Push Pull · 2 routines' }]);
    expect(giftOf(choiceIn({ ...NO_CHOICE, what: 'folder' }, plans))).toEqual({ folder: 'f' });
    expect(giftOf(choiceIn({ ...NO_CHOICE, what: 'folder' }, NO_PLANS))).toBeNull();
  });

  it('is the first program until another is picked', () => {
    expect(giftOf(choiceIn(NO_CHOICE, plans))).toEqual({ program: 'p' });
    expect(giftOf(choiceIn({ ...NO_CHOICE, programId: 'q' }, plans))).toEqual({ program: 'q' });
  });

  it('is no routines until some are ticked', () => {
    const routines = { ...NO_CHOICE, what: 'routines' as const };
    expect(giftOf(routines)).toBeNull();
    expect(giftOf({ ...routines, routineIds: new Set(['a']) })).toEqual({ routines: ['a'] });
  });

  it('says what each client got', () => {
    expect(gotText({ programs: 0, routines: 2, folders: 1 })).toBe('2 routines · 1 folder');
    expect(gotText({ programs: 1, routines: 0, folders: 0 })).toBe('1 program');
    expect(gotText({ programs: 0, routines: 0, folders: 0 })).toBe('Nothing new');
  });
});
