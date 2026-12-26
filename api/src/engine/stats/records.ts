import { estimateOneRepMax } from './one-rep-max.js';
import { isWorkSet, setVolume, type SetFacts } from './sets.js';

/**
 * Personal records as the app keeps them (`app/lib/domain/stats/records.dart`): the kinds, which
 * session holds a best, and which records a workout set. Pinned to the app by
 * `fixtures/records-by-workout.json`.
 */
export type RecordKind =
  'weight' | 'oneRepMax' | 'reps' | 'volume' | 'distance' | 'duration' | 'pace';

/** One exercise as done in one workout. */
export interface RecordSession {
  workoutId: string;
  startedAt: string;
  exerciseId: string;
  sets: SetFacts[];
}

/** A value a session offers for a kind of record, with the set behind it where there is one. */
interface Entry {
  kind: RecordKind;
  value: number;
  set: SetFacts | null;
}

/** Seconds per kilometre; none without a time and a distance. */
function paceOf(seconds: number | null, meters: number | null): number | null {
  if (seconds === null || meters === null || seconds <= 0 || meters <= 0) return null;
  return seconds / (meters / 1000);
}

function* strengthCandidates(work: readonly SetFacts[]): Generator<Entry> {
  for (const set of work) {
    const { weight, reps } = set;
    if (weight !== null && weight > 0 && (reps === null || reps > 0))
      yield { kind: 'weight', value: weight, set };
    const max = estimateOneRepMax(weight, reps);
    if (max !== null) yield { kind: 'oneRepMax', value: max, set };
    if (reps !== null && reps > 0) yield { kind: 'reps', value: reps, set };
  }
}

function* cardioCandidates(work: readonly SetFacts[], byDistance: boolean): Generator<Entry> {
  for (const set of work) {
    const { seconds, meters } = set;
    if (meters === null && !byDistance) continue;
    if (meters !== null && meters > 0) yield { kind: 'distance', value: meters, set };
    if (seconds !== null && seconds > 0) yield { kind: 'duration', value: seconds, set };
    const pace = paceOf(seconds, meters);
    if (pace !== null) yield { kind: 'pace', value: pace, set };
  }
}

function* candidates(session: RecordSession, byDistance: boolean): Generator<Entry> {
  const work = session.sets.filter(isWorkSet);
  yield* strengthCandidates(work);
  const volume = work.reduce((sum, set) => sum + setVolume(set), 0);
  if (volume > 0) yield { kind: 'volume', value: volume, set: null };
  yield* cardioCandidates(work, byDistance);
}

function beats(entry: Entry, known: Entry): boolean {
  if (entry.kind === 'pace') return entry.value < known.value;
  if (entry.value !== known.value) return entry.value > known.value;
  // Most reps: the same count at a heavier weight is the better set.
  return entry.kind === 'reps' && (entry.set?.weight ?? 0) > (known.set?.weight ?? 0);
}

/**
 * One session per exercise and workout, its sets in the order logged: an exercise done twice in a
 * workout counts once, as the app's `sessionsOf` has it.
 */
export function sessionsByWorkout(logged: readonly RecordSession[]): RecordSession[] {
  const merged = new Map<string, RecordSession>();
  for (const entry of logged) {
    const key = `${entry.workoutId}\u0000${entry.exerciseId}`;
    const known = merged.get(key);
    if (known === undefined) merged.set(key, { ...entry, sets: [...entry.sets] });
    else known.sets.push(...entry.sets);
  }
  return [...merged.values()];
}

/** A record as it fell: what was reached, what it beat and the set behind it. */
export interface RecordEvent {
  workoutId: string;
  startedAt: string;
  exerciseId: string;
  kind: RecordKind;
  value: number;
  /** The best it beat. */
  previous: number;
  /** The weight of the set behind that best: as many reps with more weight are a record too. */
  previousWeight: number | null;
  weight: number | null;
  reps: number | null;
  seconds: number | null;
  meters: number | null;
}

const eventOf = (session: RecordSession, entry: Entry, held: Entry): RecordEvent => ({
  workoutId: session.workoutId,
  startedAt: session.startedAt,
  exerciseId: session.exerciseId,
  kind: entry.kind,
  value: entry.value,
  previous: held.value,
  previousWeight: held.set?.weight ?? null,
  weight: entry.set?.weight ?? null,
  reps: entry.set?.reps ?? null,
  seconds: entry.set?.seconds ?? null,
  meters: entry.set?.meters ?? null,
});

/** The best value of each kind a session offers. */
function bestsOf(session: RecordSession, byDistance: boolean): Map<RecordKind, Entry> {
  const bests = new Map<RecordKind, Entry>();
  for (const entry of candidates(session, byDistance)) {
    const known = bests.get(entry.kind);
    if (known === undefined || beats(entry, known)) bests.set(entry.kind, entry);
  }
  return bests;
}

/**
 * Every record that ever fell, oldest first. Workouts are judged in the order they were trained;
 * the first session of an exercise sets none, there was nothing to beat. `distanceIds` are the
 * exercises logged by distance.
 */
export function recordEvents(
  sessions: readonly RecordSession[],
  distanceIds: ReadonlySet<string> = new Set(),
): RecordEvent[] {
  const ordered = [...sessions].sort((a, b) => a.startedAt.localeCompare(b.startedAt));
  const held = new Map<string, Map<RecordKind, Entry>>();
  const events: RecordEvent[] = [];
  for (const session of ordered) {
    const best = held.get(session.exerciseId) ?? new Map<RecordKind, Entry>();
    held.set(session.exerciseId, best);
    for (const [kind, entry] of bestsOf(session, distanceIds.has(session.exerciseId))) {
      const known = best.get(kind);
      if (known !== undefined && !beats(entry, known)) continue;
      if (known !== undefined) events.push(eventOf(session, entry, known));
      best.set(kind, entry);
    }
  }
  return events;
}

/** For every workout that set a record, the kinds it set per exercise. */
export function recordsByWorkout(
  sessions: readonly RecordSession[],
  distanceIds: ReadonlySet<string> = new Set(),
): Map<string, Map<string, Set<RecordKind>>> {
  const found = new Map<string, Map<string, Set<RecordKind>>>();
  for (const { workoutId, exerciseId, kind } of recordEvents(sessions, distanceIds)) {
    const exercises = found.get(workoutId) ?? new Map<string, Set<RecordKind>>();
    const kinds = exercises.get(exerciseId) ?? new Set<RecordKind>();
    found.set(workoutId, exercises.set(exerciseId, kinds.add(kind)));
  }
  return found;
}

/** How many records the workouts set: one per exercise and kind. */
export function recordCount(records: ReadonlyMap<string, Map<string, Set<RecordKind>>>): number {
  let count = 0;
  for (const exercises of records.values())
    for (const kinds of exercises.values()) count += kinds.size;
  return count;
}
