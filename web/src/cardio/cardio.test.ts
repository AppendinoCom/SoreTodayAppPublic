import { describe, expect, it } from 'vitest';
import {
  fromMeters,
  parseDistance,
  parseTime,
  stepDistance,
  stepSeconds,
  toMeters,
} from './amounts';
import { blocksShown, measuredBy, slotWithSession, withZone, zoneOf } from './blocks';
import { streakText, suggestionText, weekLine } from './CardioWeek';
import { blockTitle, bpmLabel, inRangeText, zoneLabel, zoneTarget } from './labels';
import { TEST_CATALOGUE } from './testCatalogue';
import type { CardioBlock, CardioSession, CardioWeek } from './types';

const SECONDS = { min: 5, max: 14_400 };
const DISTANCE = { min: 0.1, max: 100 };
const { zones } = TEST_CATALOGUE.builder;

describe('times and distances of a part', () => {
  it('reads minutes, a clock and a comma', () => {
    expect(['20', '1:30', '1:05:00', '7,5', '45 min'].map(parseTime)).toEqual([
      1200, 90, 3900, 450, 2700,
    ]);
    expect(['', '0', 'abc', '1:2:3:4', '-5'].map(parseTime)).toEqual([
      null,
      null,
      null,
      null,
      null,
    ]);
    expect(['5', '2,5', '3.1 mi', '0', 'x'].map(parseDistance)).toEqual([5, 2.5, 3.1, null, null]);
  });

  it("steps by the app's grid and stops at the limits", () => {
    const up = (s: number) => stepSeconds(s, true, SECONDS);
    const down = (s: number) => stepSeconds(s, false, SECONDS);
    expect([20, 58, 60, 290, 300, 630].map(up)).toEqual([25, 60, 75, 300, 360, 660]);
    expect([60, 62, 300, 330, 360, 5].map(down)).toEqual([55, 60, 285, 300, 300, 5]);
    expect([0.3, 1, 4.9, 5].map((v) => stepDistance(v, true, DISTANCE))).toEqual([
      0.4, 1.25, 5, 5.5,
    ]);
    expect([0.1, 1, 5, 5.5].map((v) => stepDistance(v, false, DISTANCE))).toEqual([
      0.1, 0.9, 4.75, 5,
    ]);
  });

  it('keeps metres whatever unit the lifter reads', () => {
    expect(toMeters(1, 'mi')).toBe(1609.34);
    expect(fromMeters(1609.34, 'mi')).toBe(1);
    expect(toMeters(2.5, 'km')).toBe(2500);
  });
});

describe('the blocks of a session', () => {
  const steady = {
    seconds: 600,
    cardio: { kind: 'steady', effort: 4, zoneTo: 2, pace: [300, 330] },
  };

  it('are set by time or by distance, never both', () => {
    expect(measuredBy(steady, 'distance', 1000)).toEqual({ meters: 1000, cardio: steady.cardio });
    expect(measuredBy({ meters: 5000, cardio: {} }, 'time', 1000)).toEqual({
      seconds: 600,
      cardio: {},
    });
  });

  it('take another zone and keep the rest of the target', () => {
    const hard = withZone(
      steady,
      zones.find(({ from, to }) => from === 4 && to === 5)!,
    );
    expect(hard.cardio).toEqual({ ...steady.cardio, effort: 7, zoneTo: 5 });
    expect(zoneOf(hard, zones, undefined)).toMatchObject({ from: 4, to: 5 });
    const read = { zone_from: 3, zone_to: 4 };
    expect(zoneOf({ cardio: { effort: 6 } }, zones, read)).toEqual({ from: 3, to: 4 });
  });

  it('show an edit at once and wait for the API to add or move one', () => {
    const before = [{ type: 'step', part: steady }] as CardioBlock[];
    const answer = { blocks: [...before, ...before] } as unknown as CardioSession;
    expect(blocksShown({ blocks: before }, answer)).toBe(before);
    expect(blocksShown({ blocks: before, add: 'steady' }, answer)).toHaveLength(2);
    expect(blocksShown({ template: 'easy' }, undefined)).toEqual([]);
  });

  it('go into a slot in place of its sets', () => {
    const slot = { id: 's', note: 'Seat 4', warmups: [{ reps: '10' }], sets: [{ reps: '8' }] };
    const session = { sets: { sets: [steady] } } as unknown as CardioSession;
    expect(slotWithSession(slot, session)).toEqual({ id: 's', note: 'Seat 4', sets: [steady] });
  });

  it('are called as in the app', () => {
    const part = (seconds: number) => ({ seconds, cardio: {} });
    expect(blockTitle({ type: 'step', part: { ...steady, cardio: { kind: 'warmup' } } })).toBe(
      'Warm-up',
    );
    const set = { work: part(30), rest: part(90), rounds: 8, rest_after_last: false };
    expect(blockTitle({ type: 'intervals', ...set })).toBe('8 × 0:30 / 1:30');
    expect([zoneLabel(2, 2), zoneLabel(4, 5)]).toEqual(['Zone 2', 'Zones 4–5']);
  });
});

it("says a target in beats only by the lifter's own zones", () => {
  const bounds = [120, 140, 155, 170];
  expect(bpmLabel(2, 3, bounds)).toBe('120–154 bpm');
  expect(bpmLabel(1, 1, bounds)).toBe('Up to 119 bpm');
  expect(bpmLabel(4, 5, bounds)).toBe('155 bpm and up');
  expect(bpmLabel(2, 2, null)).toBe('');
});

it('says a target by the talk test when the zones are not known in beats', () => {
  expect(zoneTarget(2, 2, [120, 140, 155, 170])).toBe('Zone 2 · 120–139 bpm');
  expect([1, 2, 3, 4, 5].map((zone) => zoneTarget(zone, zone, null))).toEqual([
    'Zone 1 · You can speak in full sentences',
    'Zone 2 · You can speak in full sentences',
    'Zone 3 · You can speak in short sentences',
    'Zone 4 · Only a few words at a time',
    'Zone 5 · Too hard to talk',
  ]);
  expect(zoneTarget(2, 3, null)).toBe('Zones 2–3 · You can speak in short sentences');
});

it('counts the weeks with cardio before this one', () => {
  expect([0, 1, 4].map(streakText)).toEqual([
    'First week',
    '1 week in a row before this',
    '4 weeks in a row before this',
  ]);
});

it('says what the week has and what it lacks', () => {
  const week = { target_minutes: 150, done_minutes: 30, planned_minutes: 70, left_minutes: 50 };
  expect(weekLine(week as CardioWeek)).toBe('30 of 150 min done · 70 planned · 50 left');
  expect(weekLine({ ...week, target_minutes: null } as CardioWeek)).toBe('30 min done');
  const next = { activity: 'bike', minutes: 30, effort: 'easy' } as const;
  expect(suggestionText(next, TEST_CATALOGUE.activities)).toBe('Easy · 30 min · Stationary bike');
});

describe('a guided session behind the lifter', () => {
  it('says how long it stayed in range, in whole minutes', () => {
    const guided = { intent: 'fatBurn' as const, in_range_seconds: 545, measured_seconds: 610 };
    expect(inRangeText(guided)).toBe('Fat burn: 9 of 10 min in range');
  });
});
