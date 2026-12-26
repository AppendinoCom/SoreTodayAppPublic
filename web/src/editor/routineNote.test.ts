import { describe, expect, it } from 'vitest';
import type { RoutineDocument } from './model';
import { setRoutineNote } from './routine';

describe('setRoutineNote', () => {
  const routine: RoutineDocument = { id: 'r', name: 'Push' };

  it('keeps a note and takes a blank one off', () => {
    const noted = setRoutineNote(routine, 'Elbows tucked');
    expect(noted.note).toBe('Elbows tucked');
    expect('note' in setRoutineNote(noted, '  ')).toBe(false);
    expect(routine.note).toBeUndefined();
  });
});
