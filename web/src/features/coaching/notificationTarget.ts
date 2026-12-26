import type { CoachNotification } from '../../api/types';
import { clientDayPath, clientPath, clientWorkoutPath } from '../../coaching/clientPlace';

/** The requests of coaches that wait for an answer, on the coaching page. */
export const REQUESTS_ID = 'coach-requests';

const textOf = (payload: CoachNotification['payload'], key: string): string | null => {
  const value = payload[key];
  return typeof value === 'string' && value !== '' ? value : null;
};

/**
 * What a notification opens: the workout that was finished, the day a session was missed, the
 * client who joined, or the requests that wait. Null where there is nothing to look at: a link that
 * ended, or a client who is no longer one.
 */
export function notificationTarget(
  { kind, payload }: Pick<CoachNotification, 'kind' | 'payload'>,
  clientIds: ReadonlySet<string>,
): string | null {
  if (kind === 'coach_request') return `#${REQUESTS_ID}`;
  const client = textOf(payload, 'client_user_id');
  if (client === null || !clientIds.has(client)) return null;
  const workout = textOf(payload, 'workout_id');
  if (kind === 'workout_finished' && workout) return clientWorkoutPath(client, workout);
  const day = textOf(payload, 'day');
  if (kind === 'planned_missed' && day) return clientDayPath(client, day);
  return clientPath(client);
}
