import { describe, expect, it } from 'vitest';
import { finishChange, pauseChange, resumeChange } from './workout-pause.js';

const running = { completed_at: null, paused_seconds: 60, paused_at: null };
const paused = { ...running, paused_at: '2026-12-01T08:10:00.000Z' };

describe('workout pause', () => {
  it('pauses a running workout only', () => {
    expect(pauseChange(running, '2026-12-01T08:10:00.000Z')).toEqual({
      paused_at: '2026-12-01T08:10:00.000Z',
    });
    expect(pauseChange(paused, '2026-12-01T08:20:00.000Z')).toEqual({});
    expect(pauseChange({ ...running, completed_at: '2026-12-01T09:00:00Z' }, 'x')).toEqual({});
  });

  it('adds the pause to the paused time on resuming, and nothing when not paused', () => {
    expect(resumeChange(paused, '2026-12-01T08:15:30.000Z')).toEqual({
      paused_seconds: 60 + 330,
      paused_at: null,
    });
    expect(resumeChange(running, '2026-12-01T08:15:30.000Z')).toEqual({});
    expect(resumeChange(paused, '2026-12-01T08:00:00.000Z')).toEqual({
      paused_seconds: 60,
      paused_at: null,
    });
  });

  it('ends a pause going on when the workout finishes', () => {
    expect(finishChange(paused, '2026-12-01T08:20:00.000Z')).toEqual({
      paused_seconds: 60 + 600,
      paused_at: null,
      completed_at: '2026-12-01T08:20:00.000Z',
    });
  });
});
