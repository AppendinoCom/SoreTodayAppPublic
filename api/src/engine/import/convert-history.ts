import type { ForeignHistory, ForeignSet, ForeignWorkout } from './foreign-history.js';
import {
  inputModeOf,
  resolveNames,
  type NameSources,
  type ResolvedName,
  type ResolvedNames,
} from './resolve-names.js';
import { IMPORTED_WORKOUT_PREFIX, stableIdOf } from './stable-id.js';

/** One logged set, counted among the sets of its kind. */
export interface ImportedSet {
  type: ForeignSet['kind'];
  index: number;
  weight: number | null;
  weightText: string | null;
  reps: number | null;
  seconds: number | null;
  meters: number | null;
  rir: number | null;
  restSeconds: number | null;
  cardio: ForeignSet['cardio'];
}

export interface ImportedExercise {
  exerciseId: string;
  /** `<workout id>.<place>`, the slot of the workout's plan. */
  slotId: string;
  sets: ImportedSet[];
}

/** A set of the plan as a routine document writes it: `x` times the same one. */
interface PlannedRun {
  type?: string;
  x?: number;
}

export interface ImportedSlot {
  id: string;
  exercise: string;
  warmups?: PlannedRun[];
  sets?: PlannedRun[];
  extensions?: PlannedRun[];
  input?: 'distance' | 'time';
}

/** A workout outside any program; its plan is what was done, as plain sets. */
export interface ImportedWorkout {
  id: string;
  /** The id of the workout this app's own export was made from; null for another app. */
  sourceId: string | null;
  startedAt: number;
  completedAt: number;
  name: string | null;
  plan: { id: string; name: string; slots?: ImportedSlot[] };
  exercises: ImportedExercise[];
}

export interface ImportedNote {
  exerciseId: string;
  text: string;
  createdAt: number;
}

/**
 * A file of another app as it will be taken in: the workouts, the exercises to make and the notes
 * (`app/lib/domain/import/foreign_import.dart`).
 */
export interface HistoryImport {
  history: ForeignHistory;
  names: ResolvedNames;
  /** Oldest first. */
  workouts: ImportedWorkout[];
  notes: ImportedNote[];
}

/** The id of the workout an import makes of a workout with this key. */
export const importedWorkoutId = (key: string): string =>
  `${IMPORTED_WORKOUT_PREFIX}${stableIdOf(key)}`;

/**
 * The exercises of a workout merged by the exercise they are taken in as: two names the lifter
 * mapped to one exercise become one entry.
 */
interface Entry {
  exerciseId: string;
  sets: ForeignSet[];
  notes: string[];
}

function entriesOf(workout: ForeignWorkout, resolve: (name: string) => string): Entry[] {
  const entries = new Map<string, Entry>();
  for (const exercise of workout.exercises) {
    const exerciseId = resolve(exercise.name);
    const entry = entries.get(exerciseId) ?? { exerciseId, sets: [], notes: [] };
    entries.set(exerciseId, entry);
    entry.sets.push(...exercise.sets);
    for (const note of [exercise.note, ...exercise.sets.map((set) => set.note)])
      if (note !== null && !entry.notes.includes(note)) entry.notes.push(note);
  }
  return [...entries.values()];
}

const EXTENSIONS = ['drop', 'partial', 'hold', 'myoRep', 'extension'] as const;

/** Equal sets of a plan, written once with a repeat count; none for no set. */
const runOf = (count: number, type?: string): PlannedRun[] =>
  count === 0 ? [] : [{ ...(count > 1 && { x: count }), ...(type && { type }) }];

function slotOf(id: string, { exerciseId, sets }: Entry): ImportedSlot {
  const count = (kind: ForeignSet['kind']) => sets.filter((set) => set.kind === kind).length;
  const warmups = runOf(count('warmup'));
  const working = runOf(count('working'));
  const extensions = EXTENSIONS.flatMap((kind) => runOf(count(kind), kind));
  const input = inputModeOf(sets);
  return {
    id,
    exercise: exerciseId,
    ...(warmups.length > 0 && { warmups }),
    ...(working.length > 0 && { sets: working }),
    ...(extensions.length > 0 && { extensions }),
    ...(input && { input }),
  };
}

/**
 * Effort only where the file rates it: reps in reserve as they are, an RPE as `10 − RPE`, a set
 * marked as taken to failure without a rating as 0; a warm-up rated only by RPE never has one.
 */
function rirOf(set: ForeignSet): number | null {
  if (set.rir !== null) return set.rir;
  if (set.kind === 'warmup') return null;
  if (set.rpe !== null) return 10 - set.rpe;
  return set.toFailure ? 0 : null;
}

function loggedSets(sets: readonly ForeignSet[]): ImportedSet[] {
  const counts = new Map<string, number>();
  return sets.map((set) => {
    const index = counts.get(set.kind) ?? 0;
    counts.set(set.kind, index + 1);
    return {
      type: set.kind,
      index,
      weight: set.weightKg,
      weightText: set.weightText,
      reps: set.reps,
      seconds: set.seconds,
      meters: set.meters,
      rir: rirOf(set),
      restSeconds: set.restSeconds,
      cardio: set.cardio,
    };
  });
}

/**
 * One note per exercise of the workout, written when it started. The workout's own note goes with
 * its first exercise, as the app does it.
 */
const notesOf = (workout: ForeignWorkout, entries: readonly Entry[]): ImportedNote[] =>
  entries.flatMap(({ exerciseId, notes }, index) => {
    const own = index === 0 && workout.note !== null ? [workout.note] : [];
    const text = [...own, ...notes].join('\n');
    return text === '' ? [] : [{ exerciseId, text, createdAt: workout.startedAt }];
  });

function workoutOf(foreign: ForeignWorkout, entries: readonly Entry[]): ImportedWorkout {
  const id = importedWorkoutId(foreign.key);
  const slots = entries.map((entry, place) => slotOf(`${id}.${place}`, entry));
  return {
    id,
    sourceId: foreign.sourceId,
    startedAt: foreign.startedAt,
    // A workout without a finish would count as still under way.
    completedAt: foreign.endedAt ?? foreign.startedAt,
    name: foreign.title,
    plan: { id, name: foreign.title ?? '', ...(slots.length > 0 && { slots }) },
    exercises: entries.map(({ exerciseId, sets }, place) => ({
      exerciseId,
      slotId: `${id}.${place}`,
      sets: loggedSets(sets),
    })),
  };
}

/**
 * Turns a file's history into what this app keeps. Every id comes from the file's content, so
 * taking the same file in again replaces what it brought the first time and adds nothing.
 */
export function convertHistory(history: ForeignHistory, sources: NameSources): HistoryImport {
  const names = resolveNames(history, sources);
  const resolve = (name: string) => (names.byName.get(name) as ResolvedName).exerciseId;
  const converted = history.workouts.map((foreign) => {
    const entries = entriesOf(foreign, resolve);
    return { workout: workoutOf(foreign, entries), notes: notesOf(foreign, entries) };
  });
  return {
    history,
    names,
    workouts: converted.map(({ workout }) => workout),
    notes: converted.flatMap(({ notes }) => notes),
  };
}
