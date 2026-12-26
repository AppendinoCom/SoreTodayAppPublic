import { describe, expect, it } from 'vitest';
import type { ProgramDocument, SlotDocument } from './model';
import { describeProgram } from './program';
import { updateText, withReps } from './sets';
import { tidyTexts } from './tidy';

/** Types `text` a letter at a time into a field that shows what the document holds. */
function typed(text: string, write: (value: string) => string | undefined): string {
  return [...text].reduce((shown, letter) => write(shown + letter) ?? '', '');
}

describe('typing into a field of the plan', () => {
  it('keeps the spaces between words while they are typed', () => {
    const slot: SlotDocument = { id: 's', exercise: 'lib.1' };
    expect(typed('to failure', (value) => updateText(slot, 'note', value).note)).toBe('to failure');
    expect(typed('to failure', (value) => withReps({}, value).reps)).toBe('to failure');
    const program: ProgramDocument = { id: 'p', name: 'P', days: [] };
    expect(
      typed('Four days', (value) => describeProgram(program, value, '').shortDescription),
    ).toBe('Four days');
    expect(typed('Two lines', (value) => describeProgram(program, '', value).description)).toBe(
      'Two lines',
    );
  });

  it('leaves a blank field out of the document', () => {
    expect(updateText({ id: 's', note: 'old' }, 'note', '   ').note).toBeUndefined();
    expect(withReps({ reps: '8' }, ' ').reps).toBeUndefined();
  });
});

describe('texts of a saved plan', () => {
  it('are trimmed everywhere, week patches included, and nothing else changes', () => {
    const program: ProgramDocument = {
      id: 'p',
      name: ' Split ',
      description: 'Line one\nline two ',
      days: [
        {
          id: 'd',
          name: 'Push ',
          slots: [{ id: 's', exercise: 'lib.1', note: ' slow ', sets: [{ x: 2, reps: '8-10 ' }] }],
        },
      ],
      weeks: [
        { label: 'Block 1 ', patches: { s: { note: null, sets: [{ reps: ' to failure ' }] } } },
      ],
    };
    expect(tidyTexts(program)).toEqual({
      id: 'p',
      name: 'Split',
      description: 'Line one\nline two',
      days: [
        {
          id: 'd',
          name: 'Push',
          slots: [{ id: 's', exercise: 'lib.1', note: 'slow', sets: [{ x: 2, reps: '8-10' }] }],
        },
      ],
      weeks: [{ label: 'Block 1', patches: { s: { note: null, sets: [{ reps: 'to failure' }] } } }],
    });
  });
});
