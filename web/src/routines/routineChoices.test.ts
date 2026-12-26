import { describe, expect, it } from 'vitest';
import type { Routine, RoutineFolder } from '../api/types';
import { routineChoices } from './routineChoices';

const routine = (id: string, name: string, folder: string | null, created = '2026-12-01') =>
  ({ id, name, folder_id: folder, created_at: `${created}T10:00:00Z` }) as Routine;
const folders = [{ id: 'f-home', name: 'Home' }] as RoutineFolder[];

describe('routineChoices', () => {
  it('keeps a name that is unique as it is', () => {
    expect(routineChoices([routine('a', 'Legs', 'f-home')], folders)).toEqual([
      { value: 'a', label: 'Legs' },
    ]);
  });

  it('tells routines of one name apart by folder, then by the day they were added', () => {
    const choices = routineChoices(
      [
        routine('a', 'Barbell Basics', 'f-home'),
        routine('b', 'Barbell Basics', null, '2026-12-01'),
        routine('c', 'Barbell Basics', null, '2026-12-14'),
      ],
      folders,
    );
    expect(choices.map((choice) => choice.label)).toEqual([
      'Barbell Basics · Home',
      'Barbell Basics · No folder · added Dec 1',
      'Barbell Basics · No folder · added Dec 14',
    ]);
  });
});
