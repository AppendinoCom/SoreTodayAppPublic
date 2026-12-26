import { describe, expect, it } from 'vitest';
import type { Workout } from '../../api/types';
import { minutesLabel, toLocalInput } from '../../lib/format';
import { detailsOf, isChanged, isValid, workoutChangeOf } from './workoutDetails';

const workout = {
  id: 'w',
  name: 'Legs',
  note: null,
  started_at: '2026-12-20T09:00:12.000000Z',
  completed_at: '2026-12-20T10:15:12.000000Z',
  paused_seconds: 600,
} as unknown as Workout;
const form = detailsOf(workout);

describe('the details of a workout', () => {
  it('shows how long it lasted without the pauses, and nothing for one going on', () => {
    expect(form.minutes).toBe('65');
    expect(detailsOf({ ...workout, completed_at: null }).minutes).toBe('');
  });

  it('names the minutes its summary does', () => {
    for (const seconds of [55, 89, 1799, 1800]) {
      const end = new Date(Date.parse(workout.started_at) + seconds * 1000).toISOString();
      const short = { ...workout, completed_at: end, paused_seconds: 0 };
      expect(`${detailsOf(short).minutes} min`).toBe(minutesLabel(seconds));
    }
  });

  it('sends only what was changed', () => {
    expect(isChanged(form, workout)).toBe(false);
    expect(workoutChangeOf({ ...form, name: ' Push ' }, workout)).toEqual({ name: 'Push' });
    expect(workoutChangeOf({ ...form, name: '' }, workout)).toEqual({ name: null });
    expect(workoutChangeOf({ ...form, note: '  Knees fine ' }, workout)).toEqual({
      note: 'Knees fine',
    });
    expect(isChanged({ ...form, note: '   ' }, workout)).toBe(false);
    expect(workoutChangeOf({ ...form, minutes: '90' }, workout)).toEqual({
      duration_seconds: 5400,
    });
    const startedAt = toLocalInput('2026-12-19T07:30:00.000Z');
    const moved = workoutChangeOf({ ...form, startedAt }, workout);
    expect(Object.keys(moved)).toEqual(['started_at']);
    expect(Date.parse(moved.started_at ?? '')).toBe(Date.parse('2026-12-19T07:30:00Z'));
  });

  it('takes a length of a minute to twelve hours', () => {
    for (const minutes of ['', '0', '721', '30.5'])
      expect(isValid({ ...form, minutes }, workout), minutes).toBe(false);
    expect(isValid({ ...form, minutes: '720' }, workout)).toBe(true);
    expect(isValid({ ...form, startedAt: '' }, workout)).toBe(false);
    expect(isValid(form, { ...workout, completed_at: null })).toBe(true);
  });
});
