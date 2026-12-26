import { describe, expect, it } from 'vitest';
import { toLocalInput } from '../lib/format';
import { pastWorkoutRequest } from './pastWorkout';

const now = new Date('2026-12-21T18:00:00.000Z');
const form = (change: Partial<Parameters<typeof pastWorkoutRequest>[0]> = {}) => ({
  name: '',
  routineId: '',
  startedAt: toLocalInput('2026-12-20T17:00:00.000Z'),
  minutes: '60',
  ...change,
});

describe('pastWorkoutRequest', () => {
  it('starts the workout when it began and finishes it after its minutes', () => {
    expect(pastWorkoutRequest(form({ name: '  Legs ', routineId: 'r1' }), now)).toEqual({
      start: {
        started_at: '2026-12-20T17:00:00.000Z',
        completed_at: '2026-12-20T18:00:00.000Z',
        name: 'Legs',
        routine_id: 'r1',
      },
    });
  });

  it('leaves out a blank name and no routine', () => {
    const request = pastWorkoutRequest(form(), now);
    expect(request).toMatchObject({ start: { started_at: '2026-12-20T17:00:00.000Z' } });
    expect('start' in request && Object.keys(request.start)).toEqual([
      'started_at',
      'completed_at',
    ]);
  });

  it('refuses a workout without a start, with an odd duration, or ending after now', () => {
    expect(pastWorkoutRequest(form({ startedAt: '' }), now)).toHaveProperty('error');
    expect(pastWorkoutRequest(form({ minutes: '0' }), now)).toHaveProperty('error');
    expect(pastWorkoutRequest(form({ minutes: '45.5' }), now)).toHaveProperty('error');
    expect(pastWorkoutRequest(form({ minutes: '1441' }), now)).toHaveProperty('error');
    expect(
      pastWorkoutRequest(form({ startedAt: toLocalInput('2026-12-21T17:30:00.000Z') }), now),
    ).toEqual({ error: 'A past workout ends before now.' });
  });
});
