import { isRecord, programDays } from '../plan/program-day.js';
import type { LogWorkout } from './log.js';

/**
 * What a workout is called (the app's workout_names.dart): its program day, which a week may have
 * renamed; else the name a free workout carries; null when neither is known.
 */
export function workoutName(
  { position, name }: Pick<LogWorkout, 'position' | 'name'>,
  documents: ReadonlyMap<string, unknown>,
): string | null {
  const own = name?.trim() ? name.trim() : null;
  const document = position === null ? undefined : documents.get(position.programId);
  if (position === null || !isRecord(document)) return own;
  const day = programDays(document).find((entry) => entry['id'] === position.dayId);
  if (day === undefined) return own;
  const weeks = Array.isArray(document['weeks']) ? (document['weeks'] as unknown[]) : [];
  const week = position.weekNumber >= 1 ? weeks[position.weekNumber - 1] : undefined;
  const names = isRecord(week) ? week['dayNames'] : undefined;
  const renamed = isRecord(names) ? names[position.dayId] : undefined;
  if (typeof renamed === 'string') return renamed;
  return typeof day['name'] === 'string' ? day['name'] : own;
}
