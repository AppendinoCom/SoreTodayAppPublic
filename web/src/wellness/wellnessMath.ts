import type { WellnessDay } from '../api/types';
import { addDays } from '../lib/format';

/**
 * Minutes asleep of the night the health store measured, read as the app reads it
 * (`NightSleep.fromJson` in app/lib/domain/wellness/night_sleep.dart): only a night with a start,
 * an end and its minutes asleep is one. The span from falling asleep to waking is never taken for
 * it: it holds the time awake in between.
 */
export function sleepMinutesOf(day: WellnessDay | undefined): number | null {
  const sleep = day?.values.sleep;
  if (!sleep || !isMoment(sleep.start) || !isMoment(sleep.end)) return null;
  const asleep = sleep.asleepMinutes;
  return typeof asleep === 'number' && Number.isFinite(asleep) ? Math.round(asleep) : null;
}

function isMoment(value: string | undefined): boolean {
  return value !== undefined && !Number.isNaN(Date.parse(value));
}

/** The `count` days that end on `endDay`, the oldest first; a day without data is an empty one. */
export function dayRange(days: WellnessDay[], count: number, endDay: string): WellnessDay[] {
  const byDay = new Map(days.map((day) => [day.day, day]));
  return Array.from({ length: count }, (_, index) => {
    const day = addDays(endDay, -(count - 1 - index));
    return byDay.get(day) ?? { day, values: {}, scores: null, check_in: null, updated_at: '' };
  });
}
