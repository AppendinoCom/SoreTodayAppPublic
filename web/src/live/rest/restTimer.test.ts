import { describe, expect, it, vi } from 'vitest';
import { memoryStorage } from '../testWorkout';
import { beepsUntil } from './restSound';
import { beepFor, RestClock, secondsLeft, type RestOrigin } from './restTimer';

const SET: RestOrigin = { exercise_id: 'bench', slot_id: 's1', type: 'working', set_index: 0 };
const of = { workoutId: 'w1', exerciseName: 'Bench press', origin: SET };
const REST = { seconds: 90, kind: 'set' } as const;

function clockAt(storage = memoryStorage(), tab = 'a') {
  const time = { now: 1_000_000 };
  const onTaken = vi.fn();
  const clock = new RestClock({ storage, key: 'rest', tab, now: () => time.now, onTaken });
  return { clock, time, onTaken, storage };
}

describe('a rest', () => {
  it('survives a reload: it knows when it ends', () => {
    const { clock, time, storage } = clockAt();
    clock.start(REST, of);
    const again = clockAt(storage).clock;
    expect(secondsLeft(again.timer()!, time.now + 30_000)).toBe(60);
  });

  it('is written down as taken up to the next set, however long the timer was', () => {
    const { clock, time, onTaken } = clockAt();
    clock.start(REST, of);
    time.now += 90_000;
    expect(clock.expire()).toBe(true);
    expect(onTaken).toHaveBeenLastCalledWith('w1', SET, 90);
    time.now += 30_000;
    clock.close('w1');
    expect(onTaken).toHaveBeenLastCalledWith('w1', SET, 120);
  });

  it('is over once the next set is logged, also when that one has no rest of its own', () => {
    const { clock, time, onTaken } = clockAt();
    clock.start(REST, of);
    time.now += 20_000;
    clock.close('w1');
    expect(clock.timer()).toBeNull();
    expect(onTaken).toHaveBeenCalledExactlyOnceWith('w1', SET, 20);
  });

  it('counts for nothing after half an hour away', () => {
    const { clock, time, onTaken } = clockAt();
    clock.start(REST, of);
    time.now += 31 * 60_000;
    clock.close('w1');
    expect(onTaken).not.toHaveBeenCalled();
  });

  it('gets longer and shorter, and skipped ends where it stands', () => {
    const { clock, time, onTaken } = clockAt();
    clock.start(REST, of);
    clock.shift(15);
    expect(secondsLeft(clock.timer()!, time.now)).toBe(105);
    clock.shift(-600);
    expect(secondsLeft(clock.timer()!, time.now)).toBe(0);
    time.now += 20_000;
    clock.skip();
    expect(clock.timer()).toBeNull();
    expect(onTaken).toHaveBeenLastCalledWith('w1', SET, 20);
  });

  it('stands still while the workout is paused', () => {
    const { clock, time } = clockAt();
    clock.start(REST, of);
    time.now += 30_000;
    clock.hold('w1');
    expect(clock.timer()).toBeNull();
    time.now += 600_000;
    clock.release('w1');
    expect(secondsLeft(clock.timer()!, time.now)).toBe(60);
  });

  it('is written down by one tab of the browser, not by each', () => {
    const { clock, storage } = clockAt();
    clock.start(REST, of);
    const other = clockAt(storage, 'b');
    other.time.now += 90_000;
    expect(other.clock.expire()).toBe(true);
    expect(other.onTaken).not.toHaveBeenCalled();
  });

  it('is dropped with its workout', () => {
    const { clock, time, onTaken } = clockAt();
    clock.start(REST, of);
    clock.stopFor('w1');
    time.now += 10_000;
    clock.close('w1');
    expect(clock.timer()).toBeNull();
    expect(onTaken).not.toHaveBeenCalled();
  });
});

describe('the sound of a rest', () => {
  it('counts down as the setting says, the last three seconds higher', () => {
    const heard = (setting: 'off' | 'end' | 'last5' | 'last10') =>
      Array.from({ length: 12 }, (_, at) => beepFor(setting, 11 - at));
    expect(heard('off').every((beep) => beep === null)).toBe(true);
    expect(heard('end').filter(Boolean)).toEqual(['end']);
    expect(heard('last5').filter(Boolean)).toEqual([
      ...['tick', 'tick', 'lastTick', 'lastTick', 'lastTick', 'end'],
    ]);
    expect(heard('last10').filter(Boolean)).toHaveLength(11);
  });

  it('plays only what is still to come', () => {
    expect(beepsUntil(4_500, 0, 'last10').map((due) => due.inSeconds)).toEqual([
      ...[4.5, 3.5, 2.5, 1.5, 0.5],
    ]);
    expect(beepsUntil(0, 4_000, 'last10')).toEqual([]);
  });
});
