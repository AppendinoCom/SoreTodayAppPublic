import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/percent-load.json';
import type { PlanLoad } from '../api/types';
import { pasteIntoWeeks, copyOfSlot } from './acrossWeeks';
import type { SlotDocument } from './model';
import {
  maxText,
  percentLabel,
  percentWords,
  readPercent,
  usesPercent,
  weightText,
  withMaxOf,
} from './percent';
import { applyDayEdit } from './programResolve';
import { addWorkingSet, describeTargets, setWarmupCount, slotSets, withExercise } from './sets';
import { duplicateSlot } from './slotMoves';
import { changeSlot } from './slotPatches';
import { slotIn, testProgram } from './testProgram';

const squat: SlotDocument = {
  id: 's',
  exercise: 'squat',
  warmups: [{ reps: '5', percent: '50' }],
  sets: [
    { x: 2, reps: '5', percent: '75', rir: 2 },
    { reps: '5', percent: '80-85', rir: 2 },
  ],
};
const load: PlanLoad = {
  exercise_id: 'squat',
  max_of: 'squat',
  one_rep_max_kg: 120,
  loads: [
    { percent: '50', from_kg: 60, to_kg: 60 },
    { percent: '75', from_kg: 90, to_kg: 90 },
    { percent: '80-85', from_kg: 95, to_kg: 101.25 },
  ],
};
const paused: SlotDocument = { ...squat, exercise: 'paused-squat', percentOf: 'squat' };
const nameOf = (id: string) => (id === 'squat' ? 'Back Squat' : undefined);

describe('a planned percentage', () => {
  // The cases the app and the API read too.
  it.each(shared.texts)('$value reads as $label', ({ value, label }) => {
    const read = readPercent(value);
    expect(read && percentLabel(read)).toBe(label);
  });

  it('is said with the weight the server gives, over all working sets', () => {
    expect(percentWords({ loads: [load] })(squat)).toBe('75–85% · 90–101.25 kg');
    expect(percentWords({ loads: [load], unit: 'lb' })(squat)).toBe('75–85% · 198.4–223.2 lb');
    expect(percentWords()(squat)).toBe('75–85% 1RM');
    expect(describeTargets(squat)).toBe('3 × 5 · 75–85% 1RM · RIR 2');
  });

  it('names the exercise whose maximum it is when that is another one', () => {
    const loads = [{ ...load, exercise_id: 'paused-squat' }];
    expect(percentWords({ loads, nameOf })(paused)).toBe('75–85% of Back Squat · 90–101.25 kg');
    // The loads of another slot say nothing about this one.
    expect(percentWords({ loads: [load], nameOf })(paused)).toBe('75–85% of Back Squat');
    expect(percentWords()(paused)).toBe('75–85% of another exercise');
  });

  it('has no weight while one of them is not known, such as one just typed', () => {
    expect(weightText(load, [{ min: 77, max: 77 }], 'kg')).toBeNull();
    expect(
      weightText({ ...load, one_rep_max_kg: null, loads: [] }, [{ min: 75, max: 75 }], 'kg'),
    ).toBeNull();
  });

  it('is only of a weight', () => {
    expect(usesPercent(squat)).toBe(true);
    expect(usesPercent({ ...squat, sets: [{ reps: '5' }] })).toBe(true);
    expect(usesPercent({ id: 'a', exercise: 'plank', sets: [{ reps: '5' }] })).toBe(false);
    expect(usesPercent({ ...squat, input: 'time' })).toBe(false);
    expect(percentWords()({ ...squat, input: 'time' })).toBeNull();
  });
});

describe('what is known of the maximum', () => {
  it('is said, or why it is not', () => {
    expect(maxText(load, squat, 'kg')).toBe('≈ 120 kg from the last 4 months');
    expect(maxText(undefined, squat, 'kg')).toBe('New percentages get a weight when you save');
    expect(maxText({ ...load, loads: load.loads.slice(1) }, squat, 'kg')).toBe(
      '≈ 120 kg from the last 4 months. New percentages get a weight when you save',
    );
    expect(maxText({ ...load, one_rep_max_kg: null, loads: [] }, squat, 'kg')).toContain(
      'Not known yet',
    );
    expect(maxText({ ...load, loads: [] }, squat, 'kg')).toContain('Bodyweight exercise');
    expect(maxText(undefined, { ...squat, warmups: [], sets: [{ reps: '5' }] }, 'kg')).toBeNull();
  });
});

describe('editing a slot planned in percentages', () => {
  it('counts from the exercise picked, which its own one is without saying', () => {
    expect(withMaxOf('front-squat')(squat).percentOf).toBe('front-squat');
    expect(withMaxOf('paused-squat')(paused)).not.toHaveProperty('percentOf');
  });

  it('forgets whose maximum it was with another exercise, and keeps the percentages', () => {
    const next = withExercise(paused, 'leg-press');
    expect(next).toEqual({ ...paused, exercise: 'leg-press', percentOf: undefined });
    expect('percentOf' in next).toBe(false);
  });

  it('gives the percentage to a set added or copied', () => {
    expect(slotSets(addWorkingSet(squat)).working.map((set) => set.percent)).toEqual([
      ...['75', '75', '80-85', '80-85'],
    ]);
    expect(slotSets(setWarmupCount(squat, 2)).warmups.map((set) => set.percent)).toEqual([
      ...['50', '50'],
    ]);
  });

  it('keeps it in every week and in a copy of the exercise', () => {
    const planned = applyDayEdit(
      testProgram(),
      'd1',
      [1],
      changeSlot('a', (slot) => ({ ...slot, percentOf: 'squat', sets: squat.sets! })),
    );
    const everywhere = pasteIntoWeeks(
      planned,
      'd1',
      'a',
      copyOfSlot(slotIn(planned, 1, 'd1', 'a')!),
      [...[2, 3, 4]],
    );
    for (const week of [1, 2, 3, 4])
      expect(slotIn(everywhere, week, 'd1', 'a')).toMatchObject({
        percentOf: 'squat',
        sets: squat.sets,
      });
    const doubled = applyDayEdit(everywhere, 'd1', 'all', duplicateSlot('a', 'copy'));
    const copy = slotIn(doubled, 3, 'd1', 'copy');
    expect(copy).toMatchObject({ percentOf: 'squat', sets: squat.sets });
  });

  it('does not name the exercise of the week itself as somebody else', () => {
    const own = slotIn(testProgram(), 2, 'd1', 'a')!.exercise!;
    const pasted = pasteIntoWeeks(
      testProgram(),
      'd1',
      'a',
      { sets: squat.sets, percentOf: own },
      [2],
    );
    expect(slotIn(pasted, 2, 'd1', 'a')).not.toHaveProperty('percentOf');
  });
});
