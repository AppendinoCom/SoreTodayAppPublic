import { describe, expect, it } from 'vitest';
import type { PlanChange, ProgramUpdate } from '../../../api/types';
import { asideLines, changedDays, changeText, weeksText } from './updateText';

const change = (field: PlanChange['field'], over: Partial<PlanChange> = {}): PlanChange => ({
  ...{ field, slot_id: 'd1.row', day_name: 'Pull', exercise: 'Row', weeks: [1], from: [], to: [] },
  ...over,
});

describe('a change of a plan in words', () => {
  it('names the weeks where the program has some', () => {
    expect(weeksText([1, 2, 3, 5], 8)).toBe('Weeks 1–3, 5');
    expect(weeksText([4], 8)).toBe('Week 4');
    expect(weeksText([1, 2], 2)).toBe('Every week');
    expect(weeksText([1], 1)).toBeNull();
  });

  it('says a value once where every set has it, effort always set by set', () => {
    const reps = change('reps', { from: ['8-10', '8-10'], to: ['6-8', '10'] });
    expect(changeText(reps, 'rir')).toBe('Reps 8-10 → 6-8, 10');
    const effort = change('effort', { from: [0, null], to: [1, 1] });
    expect(changeText(effort, 'rir')).toBe('RIR 0, – → 1, 1');
    expect(changeText(effort, 'rpe')).toBe('RPE 10, – → 9, 9');
    expect(changeText(change('reps', { to: ['5'] }), 'rir')).toBe('Reps – → 5');
    const oneMore = change('reps', { from: ['5', '5'], to: ['5', '5', '5'] });
    expect(changeText(oneMore, 'rir')).toBe('Reps 5, 5 → 5, 5, 5');
  });

  it('tells numbers of warm-ups and rests only where they differ', () => {
    expect(changeText(change('warmups', { from: [1], to: [2] }), 'rir')).toBe('Warm-ups 1 → 2');
    expect(changeText(change('warmups', { from: [2], to: [2] }), 'rir')).toBe(
      'Warm-up sets change',
    );
    const rest = { from: ['2 min'], to: ['3 min'] };
    expect(changeText(change('rest', rest), 'rir')).toBe('Rest 2 min → 3 min');
    expect(changeText(change('rest', { ...rest, to: [] }), 'rir')).toBe('Rest changes');
  });
});

describe('the list of changes', () => {
  const changes = [
    change('reps'),
    change('note', { slot_id: 'd1.curl' }),
    change('added', { slot_id: 'd2.squat', day_name: 'Legs', exercise: 'Squat' }),
    change('rest'),
  ];

  it('goes by day and exercise, without the notes', () => {
    expect(
      changedDays(changes).map(({ name, exercises }) => [
        name,
        exercises.map((each) => [each.name, each.changes.map(({ field }) => field)]),
      ]),
    ).toEqual([
      ['Pull', [['Row', ['reps', 'rest']]]],
      ['Legs', [['Squat', ['added']]]],
    ]);
  });

  it('counts the notes of what is taken, the videos and the new names', () => {
    const update = {
      ...{ changes, new_videos: 2, renames: [{ from: 'Row', to: 'Cable Row' }] },
    } as ProgramUpdate;
    expect(asideLines(update, new Set())).toEqual([
      'The note on 1 exercise is reworded.',
      'The videos of 2 exercises change.',
      'Row is now called Cable Row.',
    ]);
    expect(asideLines(update, new Set(['d1.curl']))).toHaveLength(2);
  });
});
