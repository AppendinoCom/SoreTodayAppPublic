import { exerciseRecords, type ExerciseRecords, type ExerciseSession } from './exercise-history.js';
import type { SetFacts } from './sets.js';

/** One exercise done in one workout, as the log holds it. */
export interface LogEntry {
  workoutId: string;
  startedAt: string;
  exerciseId: string;
  sets: SetFacts[];
}

/** The bests of one exercise across the whole log. */
export interface ExerciseBests {
  exerciseId: string;
  records: ExerciseRecords;
  sessionCount: number;
  lastAt: string;
  /** When its latest record was set: the page lists the newest records first. */
  latestRecordAt: string;
}

/** One session per workout: an exercise done twice in one workout counts once. */
export function sessionsOfLog(log: readonly LogEntry[]): ExerciseSession[] {
  const byWorkout = new Map<string, ExerciseSession>();
  for (const entry of log) {
    const session = byWorkout.get(entry.workoutId);
    if (session === undefined)
      byWorkout.set(entry.workoutId, {
        workoutId: entry.workoutId,
        startedAt: entry.startedAt,
        sets: [...entry.sets],
      });
    else session.sets.push(...entry.sets);
  }
  // An exercise skipped or never logged in a workout is no session of it.
  return [...byWorkout.values()].filter((session) => session.sets.length > 0);
}

/**
 * The bests of every exercise in `log` that has one, the newest record first (the app's records
 * page). An exercise only ever skipped, or with sets that hold nothing, is left out.
 */
export function recordsSummary(log: readonly LogEntry[]): ExerciseBests[] {
  const byExercise = new Map<string, LogEntry[]>();
  for (const entry of log)
    byExercise.set(entry.exerciseId, [...(byExercise.get(entry.exerciseId) ?? []), entry]);
  const summary: ExerciseBests[] = [];
  for (const [exerciseId, entries] of byExercise) {
    const sessions = sessionsOfLog(entries);
    const records = exerciseRecords(sessions);
    const dates = Object.values(records)
      .filter((best) => best !== null)
      .map((best) => best.startedAt);
    if (dates.length === 0) continue;
    summary.push({
      exerciseId,
      records,
      sessionCount: sessions.length,
      lastAt:
        sessions
          .map((s) => s.startedAt)
          .sort()
          .at(-1) ?? '',
      latestRecordAt: dates.sort().at(-1) ?? '',
    });
  }
  return summary.sort(
    (a, b) =>
      b.latestRecordAt.localeCompare(a.latestRecordAt) || a.exerciseId.localeCompare(b.exerciseId),
  );
}
