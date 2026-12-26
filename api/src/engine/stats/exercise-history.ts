import { estimateOneRepMax } from './one-rep-max.js';
import { isWorkSet, setVolume, type SetFacts } from './sets.js';

/** One workout in which an exercise was done, with its sets. */
export interface ExerciseSession {
  workoutId: string;
  startedAt: string;
  sets: SetFacts[];
}

export interface SessionSummary {
  workoutId: string;
  startedAt: string;
  workSets: number;
  /** Heaviest work set. */
  topWeight: number | null;
  /** Reps of the heaviest work set. */
  topReps: number | null;
  bestOneRepMax: number | null;
  volume: number;
  /** Distance of the work sets together; `null` when none has one. */
  meters: number | null;
  /** Time of the work sets together; `null` when none has one. */
  seconds: number | null;
  /** Seconds per kilometre over the work sets with a time and a distance. */
  pace: number | null;
}

export interface Record {
  value: number;
  workoutId: string;
  startedAt: string;
}

export interface ExerciseRecords {
  heaviestWeight: Record | null;
  bestOneRepMax: Record | null;
  mostReps: Record | null;
  bestSessionVolume: Record | null;
  longestSeconds: Record | null;
  longestMeters: Record | null;
  /** Seconds per kilometre of the fastest set with a time and a distance; lower is better. */
  fastestPace: Record | null;
}

const round = (value: number) => Math.round(value * 100) / 100;

export function summarizeSession(session: ExerciseSession): SessionSummary {
  const work = session.sets.filter(isWorkSet);
  const top = work.reduce<SetFacts | null>(
    (best, set) => (set.weight !== null && (best?.weight ?? -Infinity) < set.weight ? set : best),
    null,
  );
  const maxes = work.map((s) => estimateOneRepMax(s.weight, s.reps)).filter((v) => v !== null);
  const timed = work.filter((set) => paceOf(set.seconds, set.meters) !== null);
  return {
    workoutId: session.workoutId,
    startedAt: session.startedAt,
    workSets: work.length,
    topWeight: top?.weight ?? null,
    topReps: top?.reps ?? null,
    bestOneRepMax: maxes.length > 0 ? round(Math.max(...maxes)) : null,
    volume: round(work.reduce((sum, set) => sum + setVolume(set), 0)),
    meters: sumOf(work.map((set) => set.meters)),
    seconds: sumOf(work.map((set) => set.seconds)),
    pace: nullableRound(
      paceOf(sumOf(timed.map((set) => set.seconds)), sumOf(timed.map((set) => set.meters))),
    ),
  };
}

/** The sum of the values there are; `null` when there are none. */
function sumOf(values: (number | null)[]): number | null {
  const present = values.filter((value) => value !== null);
  return present.length === 0 ? null : round(present.reduce((sum, value) => sum + value, 0));
}

const nullableRound = (value: number | null) => (value === null ? null : round(value));

function best(
  sessions: readonly ExerciseSession[],
  valueOf: (session: ExerciseSession) => number | null,
): Record | null {
  let found: Record | null = null;
  for (const session of [...sessions].sort((a, b) => a.startedAt.localeCompare(b.startedAt))) {
    const value = valueOf(session);
    if (value !== null && value > 0 && (found === null || value > found.value))
      found = { value: round(value), workoutId: session.workoutId, startedAt: session.startedAt };
  }
  return found;
}

/** As [best], for a value where lower is better (a pace). */
function lowest(
  sessions: readonly ExerciseSession[],
  valueOf: (session: ExerciseSession) => number | null,
): Record | null {
  let found: Record | null = null;
  for (const session of [...sessions].sort((a, b) => a.startedAt.localeCompare(b.startedAt))) {
    const value = valueOf(session);
    if (value !== null && value > 0 && (found === null || value < found.value))
      found = { value: round(value), workoutId: session.workoutId, startedAt: session.startedAt };
  }
  return found;
}

/** Seconds per kilometre of a set with a time and a distance, as the app reckons it. */
export function paceOf(seconds: number | null, meters: number | null): number | null {
  return seconds !== null && meters !== null && seconds > 0 && meters > 0
    ? seconds / (meters / 1000)
    : null;
}

const minOf = (values: (number | null)[]): number | null => {
  const known = values.filter((v): v is number => v !== null);
  return known.length > 0 ? Math.min(...known) : null;
};

const maxOf = (values: (number | null)[]): number | null => {
  const known = values.filter((v): v is number => v !== null);
  return known.length > 0 ? Math.max(...known) : null;
};

/** The lifter's bests at an exercise; the first session that reached a best keeps it. */
export function exerciseRecords(sessions: readonly ExerciseSession[]): ExerciseRecords {
  const work = (s: ExerciseSession) => s.sets.filter(isWorkSet);
  const any = (s: ExerciseSession) => s.sets.filter((set) => set.type !== 'warmup');
  return {
    heaviestWeight: best(sessions, (s) => maxOf(work(s).map((set) => set.weight))),
    bestOneRepMax: best(sessions, (s) =>
      maxOf(work(s).map((set) => estimateOneRepMax(set.weight, set.reps))),
    ),
    mostReps: best(sessions, (s) => maxOf(work(s).map((set) => set.reps))),
    bestSessionVolume: best(sessions, (s) => work(s).reduce((sum, set) => sum + setVolume(set), 0)),
    longestSeconds: best(sessions, (s) => maxOf(any(s).map((set) => set.seconds))),
    longestMeters: best(sessions, (s) => maxOf(any(s).map((set) => set.meters))),
    fastestPace: lowest(sessions, (s) =>
      minOf(work(s).map((set) => paceOf(set.seconds, set.meters))),
    ),
  };
}
