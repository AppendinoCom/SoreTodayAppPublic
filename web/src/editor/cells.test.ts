import { describe, expect, it } from 'vitest';
import {
  intensityText,
  parsePercents,
  parseRests,
  parseRir,
  parseSeconds,
  parseWarmups,
  parseWorking,
  percentsText,
  restsText,
  rirText,
  workingText,
} from './cells';
import type { SlotDocument } from './model';
import { slotSetCounts, slotSets, slotWorkSets } from './sets';
import type { SlotChange } from './slotPatches';

const slot: SlotDocument = {
  id: 's',
  exercise: 'lib.1',
  warmups: [{ x: 2, reps: '10' }],
  sets: [
    { x: 2, reps: '8-10', rir: 1, rest: 120 },
    { reps: 'AMRAP', rir: 0, rest: 120 },
  ],
  extensions: [{ x: 2, type: 'drop', weightChange: '-25%' }, { type: 'hold' }],
};
const plain: SlotDocument = { id: 's', sets: [{ x: 3, reps: '8' }] };
const typed = (change: SlotChange | null, on = slot) => (change ? change(on) : null);

describe('cells of the day table', () => {
  it('say what an exercise prescribes', () => {
    expect(workingText(slot)).toBe('2 × 8–10, 1 × AMRAP');
    expect(rirText(slot)).toBe('1, 1, 0');
    expect(restsText(slot)).toBe('2:00');
    expect(intensityText(slot)).toBe('2 × drop, 1 × hold');
    expect([workingText(plain), rirText(plain), restsText(plain)]).toEqual(['3 × 8', '', '']);
    expect(workingText({ id: 's', sets: [{ x: 2, rest: 60 }, {}] })).toBe('3 sets');
    const row = { meters: 1500, seconds: 330 };
    expect(workingText({ id: 's', input: 'distance', sets: [{ x: 2, ...row }] })).toBe(
      '2 × 1.50 km in 5:30',
    );
  });

  it('read working sets, each set keeping its effort and rest', () => {
    const next = typed(parseWorking('1 x 5, 3x 8 - 12'))!;
    expect(workingText(next)).toBe('1 × 5, 3 × 8–12');
    expect(rirText(next)).toBe('1, 1, 0, 0');
    expect(slotSets(next).working[1]?.reps).toBe('8-12');
    expect(slotSets(next).intensity).toHaveLength(3);
  });

  it('take a target alone for every set, a count alone for the number of sets', () => {
    expect(workingText(typed(parseWorking('12-15'))!)).toBe('3 × 12–15');
    expect(workingText(typed(parseWorking('5 sets'), plain)!)).toBe('5 × 8');
    expect(workingText(typed(parseWorking('2×'), plain)!)).toBe('2 × 8');
    expect(workingText(typed(parseWorking('to failure'), plain)!)).toBe('3 × to failure');
  });

  it('read effort and rest for all sets or for each', () => {
    expect(rirText(typed(parseRir('2'))!)).toBe('2');
    expect(rirText(typed(parseRir('2, 1 0'))!)).toBe('2, 1, 0');
    expect(rirText(typed(parseRir('3, –'))!)).toBe('3, –, –');
    expect(rirText(typed(parseRir(''))!)).toBe('');
    expect(restsText(typed(parseRests('90s'))!)).toBe('1:30');
    expect(restsText(typed(parseRests('2 min, 3:30'))!)).toBe('2:00, 3:30, 3:30');
    expect(restsText(typed(parseRests(''))!)).toBe('');
  });

  it('read percentages for all sets or for each', () => {
    const percents = (text: string) => {
      const change = parsePercents(text);
      return change && slotSets(change(slot)).working.map((set) => set.percent);
    };
    expect(percents('75-80')).toEqual(['75-80', '75-80', '75-80']);
    expect(percents('75, 80; 72,5')).toEqual(['75', '80', '72.5']);
    expect(percents('75,80')).toEqual(['75', '80', '80']);
    expect(percents('72,5')).toEqual(['72.5', '72.5', '72.5']);
    expect(percents('75 %, –, 80 – 85%')).toEqual(['75', undefined, '80-85']);
    expect(percents('')).toEqual([undefined, undefined, undefined]);
    expect(percents('heavy')).toBeNull();
    expect(percents('75, x')).toBeNull();
    expect(percents('0')).toBeNull();
    expect(percentsText(parsePercents('75-80')!(slot))).toBe('75–80');
    expect(percentsText(parsePercents('75, –, 80')!(slot))).toBe('75, –, 80');
    expect(percentsText(slot)).toBe('');
  });

  it('read a rest the ways people write one', () => {
    const texts = ['2:00', '90', '3', '45 s', '1.5m', '2 min', 'soon', '2:75'];
    expect(texts.map(parseSeconds)).toEqual([120, 90, 180, 45, 90, 120, undefined, undefined]);
  });

  it('change the number of warm-ups', () => {
    expect(slotSetCounts(typed(parseWarmups('3'))!).warmups).toBe(3);
    expect(slotSetCounts(typed(parseWarmups(''))!).warmups).toBe(0);
  });

  it('count the sets of a slot, and no part of a cardio session as one', () => {
    const run = { seconds: 240, cardio: { kind: 'work', effort: 8 } };
    expect(slotWorkSets(typed(parseWarmups('3'))!)).toBe(6);
    expect(slotWorkSets({ ...slot, warmups: [], sets: [run, run], extensions: [] })).toBe(0);
  });

  it('leave everything as it is after a text nobody can read', () => {
    expect([parseWorking(''), parseWorking('0 x 8'), parseWorking('99 x 8')]).toEqual([
      null,
      null,
      null,
    ]);
    expect([parseRir('hard'), parseRests('long'), parseWarmups('two')]).toEqual([null, null, null]);
  });
});
