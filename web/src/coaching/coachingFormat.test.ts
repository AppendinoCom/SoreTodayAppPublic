import { describe, expect, it } from 'vitest';
import type { CoachNotification } from '../api/types';
import { formatMemberId, notificationText, notificationWhen, personLabel } from './coachingFormat';

const notification = (
  kind: CoachNotification['kind'],
  payload: Record<string, unknown>,
): CoachNotification => ({
  id: '00000000-0000-4000-8000-000000000001',
  kind,
  payload,
  created_at: '2026-12-18T09:00:00.000000Z',
  read_at: null,
});

describe('coaching formatting', () => {
  it('formats member ids the way people read them and falls back to them for missing names', () => {
    expect(formatMemberId('abcdefgh')).toBe('ABCD-EFGH');
    expect(formatMemberId('ABCD-EFGH')).toBe('ABCD-EFGH');
    expect(personLabel({ display_name: '  ', member_id: 'ABCDEFGH' })).toBe('ABCD-EFGH');
    expect(personLabel({ display_name: 'Robin', member_id: 'ABCDEFGH' })).toBe('Robin');
  });

  it('turns notification payloads into sentences', () => {
    expect(
      notificationText(
        notification('client_joined', {
          client_display_name: 'Anna',
          client_member_id: 'ABCDEFGH',
        }),
      ),
    ).toBe('Anna joined as your client.');
    expect(notificationText(notification('coach_request', { coach_member_id: 'WXYZ2345' }))).toBe(
      'WXYZ-2345 sent you a coaching request.',
    );
    expect(notificationText(notification('request_declined', {}))).toBe(
      'Someone declined your coaching request.',
    );
    expect(notificationText(notification('coach_ended', { coach_display_name: 'Coach A' }))).toBe(
      'Coach A ended the coaching link.',
    );
    expect(notificationText(notification('client_left', { client_display_name: 'B' }))).toBe(
      'B left the coaching link.',
    );
  });

  it('dates a missed session by the day it was planned for, anything else by when it came', () => {
    const missed = notification('planned_missed', {
      client_display_name: 'Sam Client',
      title: 'Hinge & Pull',
      day: '2026-12-20',
    });
    expect(notificationText(missed)).toBe('Sam Client missed Hinge & Pull.');
    expect(notificationWhen(missed)).toBe('Planned Sun, Dec 20');
    const finished = notification('workout_finished', { title: 'Squat & Press' });
    expect(notificationWhen(finished)).not.toContain('Planned');
  });
});
