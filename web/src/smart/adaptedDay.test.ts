import { describe, expect, it } from 'vitest';
import type { AdaptedDay } from '../api/types';
import { adaptedStart, isSameTraining, startBody, startPath } from '../live/start/startRequest';
import type { LiveWorkout } from '../api/types';
import { adaptedText, standInsOf, swapReason } from './adaptedDay';

const exercise = (id: string) => ({
  ...{ exercise_id: id, name: id, movement_id: null, thumbnail_url: null },
});
const day = (over: Partial<AdaptedDay> = {}): AdaptedDay => ({
  ...{ program_id: 'p', program_name: 'Split', cycle: 1, week_number: 2, day_id: 'd1' },
  ...{ day_name: 'Push', is_paused: false, gym: { id: 'g', name: 'Hotel' }, exercise_count: 6 },
  swaps: [
    { slot_id: 'a', from: exercise('bench'), to: exercise('press'), missing: ['barbell'] },
    { slot_id: 'b', from: exercise('fly'), to: null, missing: ['dual-cable'] },
  ],
  ...over,
});

describe('a program day adapted to the gym', () => {
  it('says what changes and why', () => {
    expect(adaptedText(day())).toBe(
      'The same muscles and sets, 1 exercise swapped for what Hotel has.',
    );
    expect(adaptedText(day({ is_paused: true, swaps: [] }))).toBe(
      'Your program is not running, so the day is trained as a workout of its own.',
    );
    expect(adaptedText(day({ is_paused: true }))).toBe(
      'Your program is not running, so the day is trained as a workout of its own, with 1 exercise swapped for what Hotel has.',
    );
    expect(swapReason(day(), day().swaps[0]!)).toBe('Hotel has no barbell.');
  });

  it('starts with the swaps that found a stand-in, as that day of the program', () => {
    expect(standInsOf(day())).toEqual([{ slot_id: 'a', exercise_id: 'press' }]);
    const request = adaptedStart(day());
    expect(startPath(request)).toBe('/v1/smart-workout/program-day/start');
    expect(startBody(request, 'w')).toEqual({
      ...{ id: 'w', week_number: 2, day_id: 'd1' },
      swaps: [{ slot_id: 'a', exercise_id: 'press' }],
    });
    const running = { program_id: 'p', week_number: 2, day_id: 'd1' } as LiveWorkout;
    expect(isSameTraining(request, running)).toBe(true);
    expect(isSameTraining(request, { ...running, day_id: 'd2' })).toBe(false);
  });
});
