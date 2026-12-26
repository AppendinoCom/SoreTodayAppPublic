import { describe, expect, it } from 'vitest';
import type { SheetChange } from '../api/types';
import { withPending } from './projection';
import { exercise, line, workout } from './testWorkout';

const at = '2026-12-22T09:00:00.000Z';
const texts = (...changes: SheetChange[]) => {
  const pending = changes.map((change, index) => ({ id: String(index), change }));
  const shown = withPending(workout([exercise('bench', [line('working', 0)])]), pending);
  return shown.exercises[0]!.notes.map(({ text }) => text);
};
const add = (text: string, second: number): SheetChange => ({
  ...{ kind: 'save_note', exercise_id: 'bench', note_id: null, text },
  at: at.replace('00.000', `0${second}.000`),
});
const idOf = (second: number) => `bench@${at.replace('00.000', `0${second}.000`)}`;

describe('notes still on their way to the server', () => {
  it('show at once, the newest first, and are found by the name they will have', () => {
    expect(texts(add('Seat 4', 1), add('Slow', 2))).toEqual(['Slow', 'Seat 4']);
    expect(
      texts(add('Seat 4', 1), add('Slow', 2), {
        ...{ kind: 'save_note', exercise_id: 'bench', note_id: idOf(1), text: 'Seat 5' },
      }),
    ).toEqual(['Slow', 'Seat 5']);
  });

  it('are put in order and taken away', () => {
    const both = [add('Seat 4', 1), add('Slow', 2)];
    expect(
      texts(...both, { kind: 'order_notes', exercise_id: 'bench', note_ids: [idOf(1)] }),
    ).toEqual(['Seat 4', 'Slow']);
    expect(texts(...both, { kind: 'delete_note', exercise_id: 'bench', note_id: idOf(2) })).toEqual(
      ['Seat 4'],
    );
  });

  it('stand on the workout; a blank one takes it off', () => {
    const noteOf = (text: string) =>
      withPending(workout([]), [{ id: '1', change: { kind: 'note_workout', text } }]).note;
    expect(noteOf(' Tired ')).toBe('Tired');
    expect(noteOf('  ')).toBeNull();
  });
});
