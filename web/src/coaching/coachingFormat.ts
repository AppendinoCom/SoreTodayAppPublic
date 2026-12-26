import type { CoachNotification } from '../api/types';
import { formatDateTime, formatDay } from '../lib/format';
import { routineText } from '../text/planTexts';
import { t } from '../text/text';

/** The form shown to people: `ABCD-EFGH`. */
export function formatMemberId(memberId: string): string {
  const raw = memberId.replace(/[\s-]+/g, '').toUpperCase();
  return raw.length === 8 ? `${raw.slice(0, 4)}-${raw.slice(4)}` : raw;
}

/** A display name when set, otherwise the formatted member id. */
export function personLabel(person: { display_name?: string | null; member_id: string }): string {
  return person.display_name?.trim() || formatMemberId(person.member_id);
}

function payloadLabel(payload: Record<string, unknown>, prefix: string): string {
  const name = payload[`${prefix}_display_name`];
  const memberId = payload[`${prefix}_member_id`];
  if (typeof name === 'string' && name.trim() !== '') return name.trim();
  if (typeof memberId === 'string' && memberId.trim() !== '') return formatMemberId(memberId);
  return t('Someone');
}

function titleOf(payload: Record<string, unknown>): string | null {
  const title = payload.title;
  return typeof title === 'string' && title.trim() !== '' ? routineText(title.trim()) : null;
}

function finishedText(payload: Record<string, unknown>): string {
  const client = payloadLabel(payload, 'client');
  const title = titleOf(payload);
  const records = typeof payload.records === 'number' && payload.records > 0 ? payload.records : 0;
  return title === null
    ? t(
        '{records, plural, =0{{client} finished a workout.} one{{client} finished a workout with {records} record.} other{{client} finished a workout with {records} records.}}',
        { client, records },
      )
    : t(
        '{records, plural, =0{{client} finished {title}.} one{{client} finished {title} with {records} record.} other{{client} finished {title} with {records} records.}}',
        { client, title, records },
      );
}

function missedText(payload: Record<string, unknown>): string {
  const client = payloadLabel(payload, 'client');
  const title = titleOf(payload);
  return title === null
    ? t('{client} missed a planned session.', { client })
    : t('{client} missed {title}.', { client, title });
}

const planDayOf = (payload: Record<string, unknown>): string | null =>
  typeof payload.day === 'string' ? payload.day : null;

export function notificationText(notification: CoachNotification): string {
  const payload = notification.payload as Record<string, unknown>;
  switch (notification.kind) {
    case 'coach_request':
      return t('{coach} sent you a coaching request.', { coach: payloadLabel(payload, 'coach') });
    case 'client_joined':
      return t('{client} joined as your client.', { client: payloadLabel(payload, 'client') });
    case 'request_declined':
      return t('{client} declined your coaching request.', {
        client: payloadLabel(payload, 'client'),
      });
    case 'coach_ended':
      return t('{coach} ended the coaching link.', { coach: payloadLabel(payload, 'coach') });
    case 'client_left':
      return t('{client} left the coaching link.', { client: payloadLabel(payload, 'client') });
    case 'workout_finished':
      return finishedText(payload);
    case 'planned_missed':
      return missedText(payload);
    default:
      return t('Coaching update');
  }
}

/**
 * The line under a notification: the day a missed session was planned for, else when it came. A
 * missed session's notification is made at the end of its day in UTC, which east of UTC is already
 * the next morning, so that time is never shown for it.
 */
export function notificationWhen(notification: CoachNotification): string {
  const day =
    notification.kind === 'planned_missed'
      ? planDayOf(notification.payload as Record<string, unknown>)
      : null;
  return day === null
    ? formatDateTime(notification.created_at)
    : t('Planned {day}', { day: formatDay(day) });
}
