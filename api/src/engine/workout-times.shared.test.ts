import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/workout-times.json' with { type: 'json' };
import { changedTimes, movedBy, startShift } from './workout-times.js';

const time = (moment: string | null | undefined) => (moment ? Date.parse(moment) : null);

describe('correcting the times of a workout', () => {
  /** The cases the app reads too (`fixtures/workout-times.json`). */
  for (const { name, startedAt, completedAt, pausedSeconds, setsLoggedAt, ...c } of shared.cases)
    it(name, () => {
      const times = {
        started_at: startedAt,
        completed_at: completedAt,
        paused_seconds: pausedSeconds,
        paused_at: null,
      };
      const change = {
        started_at: c.change.startedAt,
        duration_seconds: c.change.durationSeconds,
      };
      const after = { ...times, ...changedTimes(times, change) };
      expect(after.started_at).toBe(c.change.startedAt);
      expect(time(after.completed_at)).toBe(time(c.after.completedAt));
      expect(after.paused_seconds).toBe(c.after.pausedSeconds);
      expect(setsLoggedAt.map((at) => time(movedBy(at, startShift(times, change))))).toEqual(
        c.after.setsLoggedAt.map(time),
      );
    });

  const finished = {
    started_at: '2026-12-20T09:00:00.000123Z',
    completed_at: '2026-12-20T10:00:00.000456Z',
    paused_seconds: 300,
    paused_at: null,
  };

  it('keeps the length and the pauses of a workout that only moves', () => {
    expect(changedTimes(finished, { started_at: '2026-12-20T07:00:00.000123Z' })).toEqual({
      started_at: '2026-12-20T07:00:00.000123Z',
      completed_at: '2026-12-20T08:00:00.000456Z',
    });
  });

  it('leaves the end of an unfinished workout open and takes an end that is given', () => {
    const start = '2026-12-20T08:00:00.000000Z';
    expect(changedTimes({ ...finished, completed_at: null }, { started_at: start })).toEqual({
      started_at: start,
    });
    expect(changedTimes(finished, { completed_at: null })).toEqual({ completed_at: null });
  });
});
