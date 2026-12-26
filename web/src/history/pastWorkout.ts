import { fromLocalInput } from '../lib/format';
import { t } from '../text/text';

/** The "Log a past workout" form, as its inputs hold it. */
export interface PastWorkoutForm {
  name: string;
  routineId: string;
  /** A datetime-local value. */
  startedAt: string;
  minutes: string;
}

/** One `POST /v1/workouts`: the workout is created finished, so a failure leaves nothing open. */
export interface PastWorkoutRequest {
  start: { name?: string; routine_id?: string; started_at: string; completed_at: string };
}

const MAX_MINUTES = 24 * 60;

/**
 * The one write a forgotten workout takes, or why the form cannot be logged: it starts at a
 * moment that has passed and lasts 1 minute to a day, ending no later than `now`.
 */
export function pastWorkoutRequest(
  form: PastWorkoutForm,
  now: Date,
): PastWorkoutRequest | { error: string } {
  if (form.startedAt === '') return { error: t('Pick when the workout started.') };
  const startedAt = fromLocalInput(form.startedAt);
  const minutes = Number(form.minutes);
  if (!Number.isInteger(minutes) || minutes < 1 || minutes > MAX_MINUTES)
    return { error: t('The duration is a whole number of minutes, up to a day.') };
  const completedAt = new Date(Date.parse(startedAt) + minutes * 60_000);
  if (completedAt > now) return { error: t('A past workout ends before now.') };
  const name = form.name.trim();
  return {
    start: {
      started_at: startedAt,
      completed_at: completedAt.toISOString(),
      ...(name !== '' && { name }),
      ...(form.routineId !== '' && { routine_id: form.routineId }),
    },
  };
}
