import { expect, it } from 'vitest';
import { memoryStorage } from '../testWorkout';
import { elapsed, isPaused } from './partClock';
import { clockKey, PartClocks } from './partClocks';

const parts = [{ seconds: 60 }, { seconds: 60 }];
const key = clockKey('w', '/row');

function clocks(storage = memoryStorage()) {
  const time = { now: Date.parse('2026-12-22T18:00:00.000Z') };
  const make = () => new PartClocks({ storage, key: 'c', now: () => time.now });
  return { time, make, storage };
}

it('runs on over a reload, but not for ever', () => {
  const { time, make } = clocks();
  make().press(key, parts, 'start');
  time.now += 70_000;
  const again = make().settle(key, parts);
  expect(again).toMatchObject({ index: 1, done: [60] });
  // What was seen to stays so: a part deleted since is not logged once more.
  const seeing = make();
  seeing.see(key, 1);
  expect(make().of(key, parts).seen).toBe(1);
  // The session was changed since: its clock begins anew.
  expect(make().of(key, [...parts, { seconds: 30 }]).startedAt).toBeNull();
  time.now += 24 * 60 * 60 * 1000;
  expect(make().of(key, parts).startedAt).toBeNull();
});

it('stands still with its workout, but stays paused where the lifter paused it', () => {
  const { time, make } = clocks();
  const own = make();
  const other = clockKey('w', '/bike');
  for (const each of [key, other, clockKey('x', '/row')]) own.press(each, parts, 'start');
  time.now += 10_000;
  own.press(other, parts, 'pause');
  own.hold('w');
  expect(isPaused(own.of(clockKey('x', '/row'), parts))).toBe(false);
  time.now += 300_000;
  own.release('w');
  time.now += 5_000;
  expect(elapsed(own.of(key, parts), time.now)).toBe(15);
  expect(isPaused(own.of(other, parts))).toBe(true);
});

it('forgets the clock of an exercise, or of a whole workout', () => {
  const { make } = clocks();
  const own = make();
  const other = clockKey('w', '/bike');
  for (const each of [key, other]) own.press(each, parts, 'start');
  own.forget('w', '/row');
  expect(Object.keys(own.snapshot())).toEqual([other]);
  own.forget('w');
  expect(own.snapshot()).toEqual({});
});
