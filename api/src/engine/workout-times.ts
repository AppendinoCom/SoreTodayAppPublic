import { instantOf, parseInstant, type Instant } from './sync/instant.js';

/** When a workout took place, as its row holds it. */
export interface WorkoutTimes {
  started_at: string;
  completed_at: string | null;
  paused_seconds: number;
  paused_at: string | null;
}

export interface TimesChange {
  started_at?: string | undefined;
  completed_at?: string | null | undefined;
  /** How long it lasted without pauses. */
  duration_seconds?: number | undefined;
}

/** A moment `ms` later; the microseconds it has stay. */
export function movedBy(moment: string, ms: number): Instant {
  const moved = instantOf(new Date(Date.parse(moment) + ms));
  const micros = parseInstant(moment)?.slice(23, 26) ?? '000';
  return `${moved.slice(0, 23)}${micros}Z` as Instant;
}

/** How far the start of a workout moves, in milliseconds. */
export const startShift = (times: WorkoutTimes, change: TimesChange): number =>
  change.started_at === undefined
    ? 0
    : Date.parse(change.started_at) - Date.parse(times.started_at);

/**
 * The times after a correction (the app's `setTimes`). A finished workout that only moves lasts as
 * long as before; a duration given is the time trained, so it leaves no pause.
 */
export function changedTimes(times: WorkoutTimes, change: TimesChange): Partial<WorkoutTimes> {
  const start = change.started_at ?? times.started_at;
  const moved = change.started_at === undefined ? {} : { started_at: start };
  if (change.duration_seconds !== undefined) {
    const completed_at = movedBy(start, change.duration_seconds * 1000);
    return { ...moved, completed_at, paused_seconds: 0, paused_at: null };
  }
  if (change.completed_at !== undefined) return { ...moved, completed_at: change.completed_at };
  if (times.completed_at === null) return moved;
  return { ...moved, completed_at: movedBy(times.completed_at, startShift(times, change)) };
}
