import type {
  BackupPosition,
  BackupSet,
  BackupSlotChange,
  BackupWorkout,
} from '../../backup/backup-format.js';
import { entries, isEntry, text, whole, type Entry } from '../../plan-file/legacy/read.js';
import {
  resolveProgramDay,
  resolveRunDay,
  type JsonRecord,
  type ResolvedDay,
  type SlotChangeRef,
} from '../../plan/program-day.js';
import { groupBy } from '../../stats/log.js';
import { weekNumberOf, type OldAppIndex } from './old-app-index.js';
import { textOf, type OldAppMoment, type ReadMoment } from './old-app-moment.js';

/** A set of the old app's log, which is one flat list per exercise. */
interface LoggedRow {
  exercise: string;
  data: Entry;
  isWarmup: boolean;
  setIndex: number;
  cycle: number;
  logged: OldAppMoment;
  modifiedAt: number | null;
}

const STALE = 10 * 24 * 60 * 60_000;

/**
 * The old app kept the date of the earlier cycle on a set done again in a later one, and put the
 * real time into `modifiedAt`. Like the old app itself, the later one counts when they are more
 * than ten days apart.
 */
function rowOf(exercise: string, data: Entry, read: ReadMoment): LoggedRow | null {
  const recorded = read(data['date']);
  if (recorded === null) return null;
  const modified = read(data['modifiedAt']);
  const cycle = whole(data['cycle']) ?? 1;
  const isStale = cycle > 1 && modified !== null && modified.at - recorded.at > STALE;
  return {
    ...{ exercise, data, cycle },
    isWarmup: data['setType'] === 'warmup',
    setIndex: whole(data['setIndex']) ?? 0,
    logged: isStale ? modified : recorded,
    modifiedAt: isStale ? null : (modified?.at ?? null),
  };
}

/**
 * The sets of `logs`, then those of the history across programs that the log of the program no
 * longer has. `skipped`: how many have no date.
 */
function readRows(json: Entry, read: ReadMoment): { rows: LoggedRow[]; skipped: number } {
  const seen = new Set<string>();
  const rows: LoggedRow[] = [];
  let skipped = 0;
  for (const source of ['logs', 'globalExerciseHistory']) {
    const byExercise = isEntry(json[source]) ? Object.entries(json[source]) : [];
    for (const [exercise, sets] of byExercise)
      for (const data of entries(sets)) {
        const row = rowOf(exercise, data, read);
        if (row === null) {
          skipped += 1;
          continue;
        }
        const key = JSON.stringify([exercise, data['date'], row.isWarmup, row.setIndex]);
        if (!seen.has(key)) rows.push(row);
        seen.add(key);
      }
  }
  return { rows, skipped };
}

function positionOf({ data, cycle }: LoggedRow, index: OldAppIndex): BackupPosition | null {
  const day = index.dayIdOf(data['day']);
  const week = weekNumberOf(data['week']);
  if (day === null || week === null) return null;
  return { program: text(data['programId']) ?? index.program.id, cycle, week, day };
}

/** All sets of one day of a run are one workout, however often it was begun. */
function workoutIdOf(row: LoggedRow, at: BackupPosition | null): string {
  if (at !== null) return `${at.program}-c${at.cycle}-w${at.week}-${at.day}`;
  return text(row.data['sessionId']) ?? `legacy-free-${row.logged.day}`;
}

const NUMBER = /^\s*[+-]?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?\s*$/i;

/** A weight as a number, or as the text it was written in (`BW`, `Z`). */
function weightOf(value: unknown): Pick<BackupSet, 'weight' | 'weightText'> {
  if (typeof value === 'number') return { weight: value };
  if (typeof value !== 'string' || value === '') return {};
  return NUMBER.test(value) ? { weight: Number(value) } : { weightText: value };
}

function setOf({ data, isWarmup, setIndex, logged, modifiedAt }: LoggedRow): BackupSet {
  const reps = whole(data['reps']);
  const rest = whole(data['restSecondsActual']);
  const { rir } = data;
  return {
    ...(isWarmup && { type: 'warmup' }),
    index: setIndex,
    ...weightOf(data['weight']),
    ...(reps !== undefined && { reps }),
    ...(typeof rir === 'number' && { rir }),
    ...(rest !== undefined && { rest }),
    at: textOf(logged.at),
    ...(modifiedAt !== null && { modifiedAt: textOf(modifiedAt) }),
  };
}

/** One row a set, the latest of several, in the order of the sets; the rows come oldest first. */
function setsOf(rows: readonly LoggedRow[]): BackupSet[] {
  const latest = new Map(rows.map((row) => [`${row.isWarmup}.${row.setIndex}`, row]));
  return [...latest.values()]
    .sort((a, b) => Number(b.isWarmup) - Number(a.isWarmup) || a.setIndex - b.setIndex)
    .map(setOf);
}

/** When the day of the run was marked done; older exports leave the first cycle out of the key. */
function completedAt(json: Entry, { data, cycle }: LoggedRow, read: ReadMoment): number | null {
  const days = isEntry(json['completedDays']) ? json['completedDays'] : {};
  const key = `${String(data['week'])}_${String(data['day'])}`;
  const day = days[`Cycle ${cycle}_${key}`] ?? (cycle === 1 ? days[key] : undefined);
  return isEntry(day) ? (read(day['completedAt'])?.at ?? null) : null;
}

const slotIdOf = (slot: JsonRecord | undefined): string | null =>
  slot === undefined ? null : String(slot['id']);

/** Finds the slot an exercise was done for on a day of the run. */
function createSlotFinder(index: OldAppIndex, changes: readonly BackupSlotChange[]) {
  const { program } = index;
  const swaps = changes.map((change): SlotChangeRef => ({
    ...{ slotId: change.slot, cycle: change.cycle, weekNumber: change.week, dayId: change.day },
    ...{ patch: change.patch ?? null, changedAt: change.changedAt ?? null },
  }));
  const subs = new Map(index.exercises.map((exercise) => [exercise.id, exercise.subs ?? []]));
  const holding = (day: ResolvedDay | null, exerciseId: string) =>
    slotIdOf(day?.slots.find((slot) => slot['exercise'] === exerciseId));
  /** A slot of the day that was swapped to the exercise at some point. */
  const swappedTo = (day: ResolvedDay | null, exerciseId: string) => {
    const ids = new Set(day?.slots.map((slot) => String(slot['id'])));
    const swap = swaps.find(
      ({ slotId, patch }) => ids.has(slotId) && patch?.['exercise'] === exerciseId,
    );
    return swap?.slotId ?? null;
  };
  /** A slot of the day that offers the exercise as a substitution. */
  const offering = (day: ResolvedDay | null, exerciseId: string) =>
    slotIdOf(
      day?.slots.find((slot) => {
        const own = slot['subs'];
        const offered = Array.isArray(own) ? own : (subs.get(String(slot['exercise'])) ?? []);
        return offered.includes(exerciseId);
      }),
    );
  return (at: BackupPosition | null, exerciseId: string): string | null => {
    if (at === null || at.program !== program.id) return null;
    const day = { cycle: at.cycle, weekNumber: at.week, dayId: at.day };
    const base = resolveProgramDay(program, at.week, at.day);
    return (
      holding(resolveRunDay(program, swaps, day), exerciseId) ??
      holding(base, exerciseId) ??
      swappedTo(base, exerciseId) ??
      offering(base, exerciseId)
    );
  };
}

export interface OldAppLog {
  /** Oldest first. */
  workouts: BackupWorkout[];
  /** Sets without a date. */
  skipped: number;
}

/**
 * The workouts of an export, made of its flat list of sets (the app's `importLegacyWorkouts`).
 * Sets outside the program are grouped by their session, or else by their day.
 */
export function workoutsOf(
  json: Entry,
  index: OldAppIndex,
  {
    changes,
    warnings,
    read,
  }: { changes: BackupSlotChange[]; warnings: string[]; read: ReadMoment },
): OldAppLog {
  const { rows, skipped } = readRows(json, read);
  const byWorkout = groupBy(rows, (row) => workoutIdOf(row, positionOf(row, index)));
  const slotFor = createSlotFinder(index, changes);
  let unplaced = 0;
  const workouts = [...byWorkout].map(([id, unsorted]) => {
    const sorted = unsorted.toSorted((a, b) => a.logged.at - b.logged.at);
    const first = sorted[0]!;
    const position = positionOf(first, index);
    if (position === null) unplaced += 1;
    const completed = completedAt(json, first, read);
    const workout: BackupWorkout = {
      ...{ id, startedAt: textOf(first.logged.at) },
      ...(completed !== null && { completedAt: textOf(completed) }),
      ...(position !== null && { position }),
      exercises: [...groupBy(sorted, ({ exercise }) => exercise)].map(([name, sets]) => {
        const exercise = index.exerciseIdOf(name);
        const slot = slotFor(position, exercise);
        return { exercise, ...(slot !== null && { slot }), sets: setsOf(sets) };
      }),
    };
    return { at: first.logged.at, workout };
  });
  if (unplaced > 0) warnings.push(`${unplaced} workouts could not be placed in the program`);
  return {
    workouts: workouts.sort((a, b) => a.at - b.at).map(({ workout }) => workout),
    skipped,
  };
}
