import type { Workout } from '../../api/types';
import { fromLocalInput, toLocalInput, wholeMinutes } from '../../lib/format';

/** What the details of a workout hold as they are typed. */
export interface WorkoutDetails {
  name: string;
  startedAt: string;
  /** How long a finished workout lasted, pauses left out; blank for one going on. */
  minutes: string;
  note: string;
}

/** The app takes a length between a minute and twelve hours. */
export const LONGEST_MINUTES = 12 * 60;

/** Minutes trained in a finished workout, pauses left out: the number its summary shows. */
function trainedMinutes({ started_at, completed_at, paused_seconds }: Workout): number | null {
  if (completed_at === null) return null;
  const seconds = (Date.parse(completed_at) - Date.parse(started_at)) / 1000 - paused_seconds;
  return wholeMinutes(seconds);
}

export function detailsOf(workout: Workout): WorkoutDetails {
  return {
    name: workout.name ?? '',
    startedAt: toLocalInput(workout.started_at),
    minutes: String(trainedMinutes(workout) ?? ''),
    note: workout.note ?? '',
  };
}

const orNone = (text: string): string | null => (text.trim() === '' ? null : text.trim());

/**
 * What the details form sends: only what was changed. A start or a length left alone is not sent,
 * so its seconds stay; a start that moves takes the sets and the end with it (the API does).
 */
export function workoutChangeOf(form: WorkoutDetails, workout: Workout) {
  const was = detailsOf(workout);
  const name = orNone(form.name);
  const note = orNone(form.note);
  return {
    ...(name !== workout.name && { name }),
    ...(note !== workout.note && { note }),
    ...(form.startedAt !== was.startedAt && { started_at: fromLocalInput(form.startedAt) }),
    ...(form.minutes !== was.minutes && { duration_seconds: Number(form.minutes) * 60 }),
  };
}

export const isChanged = (form: WorkoutDetails, workout: Workout): boolean =>
  Object.keys(workoutChangeOf(form, workout)).length > 0;

/** Whether it can be saved: a start, and for a finished workout a length the app takes. */
export function isValid(form: WorkoutDetails, workout: Workout): boolean {
  if (form.startedAt === '') return false;
  if (workout.completed_at === null || form.minutes === detailsOf(workout).minutes) return true;
  const minutes = Number(form.minutes);
  return Number.isInteger(minutes) && minutes >= 1 && minutes <= LONGEST_MINUTES;
}
