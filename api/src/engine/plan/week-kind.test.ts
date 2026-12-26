import { describe, expect, it } from 'vitest';
import { programWeekKind, weekKindOf } from './week-kind.js';

describe('the kind of a program week', () => {
  it('is read from the label when not set', () => {
    expect(weekKindOf({ label: 'Intro Week' })).toBe('intro');
    expect(weekKindOf({ label: 'intro' })).toBe('intro');
    expect(weekKindOf({ label: 'Block 2 - Deload Week' })).toBe('deload');
    expect(weekKindOf({ label: 'DELOAD' })).toBe('deload');
    expect(weekKindOf({ label: 'Block 1' })).toBe('normal');
    expect(weekKindOf({ label: 'Introduction' })).toBe('normal');
    expect(weekKindOf({})).toBe('normal');
    expect(weekKindOf(null)).toBe('normal');
  });

  it('is the explicit kind whatever the label says', () => {
    expect(weekKindOf({ label: 'Block 2 - Deload Week', kind: 'normal' })).toBe('normal');
    expect(weekKindOf({ label: 'Intro Week', kind: 'deload' })).toBe('deload');
    expect(weekKindOf({ label: 'Week 3', kind: 'intro' })).toBe('intro');
  });

  it('falls back to the label for a kind it does not know', () => {
    expect(weekKindOf({ label: 'Deload', kind: 'taper' })).toBe('deload');
  });

  it('of a week of a program, from 1; normal past the weeks or without any', () => {
    const program = { weeks: [{ label: 'Intro Week' }, { label: 'Week 2' }, { kind: 'deload' }] };
    expect([1, 2, 3, 4].map((week) => programWeekKind(program, week))).toEqual([
      'intro',
      'normal',
      'deload',
      'normal',
    ]);
    expect(programWeekKind({ days: [] }, 1)).toBe('normal');
  });
});
