import { describe, expect, it } from 'vitest';
import type { CoachNotification } from '../../api/types';
import { notificationTarget } from './notificationTarget';

const clients = new Set(['anna']);
const target = (kind: CoachNotification['kind'], payload: Record<string, unknown>) =>
  notificationTarget({ kind, payload: { client_user_id: 'anna', ...payload } }, clients);

describe('what a coaching notification opens', () => {
  it('is the workout a client finished', () => {
    expect(target('workout_finished', { workout_id: 'w 1' })).toBe(
      '/coaching/clients/anna/workouts/w%201',
    );
  });

  it('is the day a session was missed', () => {
    expect(target('planned_missed', { day: '2026-12-20' })).toBe(
      '/coaching/clients/anna?day=2026-12-20',
    );
  });

  it('is the client who joined', () => {
    expect(target('client_joined', {})).toBe('/coaching/clients/anna');
  });

  it('are the requests that wait for a request', () => {
    expect(target('coach_request', { client_user_id: undefined })).toBe('#coach-requests');
  });

  it('is nothing for a link that ended or who is no client any more', () => {
    expect(target('client_left', { client_user_id: 'ben' })).toBeNull();
    expect(target('workout_finished', { client_user_id: 'ben', workout_id: 'w' })).toBeNull();
    expect(target('coach_ended', { client_user_id: undefined })).toBeNull();
  });
});
