import type { Exercise, LiveExercise, LiveSet, LiveWorkout, SheetChange } from '../api/types';
import type { PendingChange } from './outbox/outbox';
import { isNoteChange, noted, type NoteChange } from './noteProjection';
import { replanned, swappedIn } from './planProjection';
import { progressOf } from './progress';
import {
  countedLines,
  isExtension,
  isWarmup,
  lineAt,
  nextIndex,
  samePlace,
  type SetPlace,
} from './types';

/**
 * The workout as it will be once the server has the changes still on their way. The server lays the
 * workout out; this only shows the lifter's own changes at once and gives way to its answer.
 */

type Of<K extends SheetChange['kind']> = Extract<SheetChange, { kind: K }>;

const TYPE_ORDER = ['warmup', 'working', 'drop', 'partial', 'hold', 'myoRep', 'extension'];
const orderOf = (type: string): number => {
  const at = TYPE_ORDER.indexOf(type);
  return at < 0 ? TYPE_ORDER.length : at;
};

/** Which sets may be taken out follows from the others: the last one that counts stays. */
function withLines(exercise: LiveExercise, lines: LiveSet[]): LiveExercise {
  const counted = countedLines({ lines }).length;
  return {
    ...exercise,
    lines: lines.map((line) => {
      const removable = isWarmup(line) ? lines.length > 1 : counted > 1;
      return line.removable === removable ? line : { ...line, removable };
    }),
  };
}

/** A set beyond the plan, after the last of its kind. */
function withLine(exercise: LiveExercise, place: SetPlace): LiveExercise {
  const { lines } = exercise;
  const ofKind = lines.findLastIndex((line) => line.type === place.type);
  const at =
    ofKind >= 0 ? ofKind : lines.findLastIndex((line) => orderOf(line.type) <= orderOf(place.type));
  const added: LiveSet = {
    ...({ type: place.type, set_index: place.set_index } as Pick<LiveSet, 'type' | 'set_index'>),
    ...{ extra: true, removable: true, logged: null, previous: null, suggested: null, tip: null },
    planned: ofKind >= 0 ? lines[ofKind]!.planned : null,
  };
  return withLines(exercise, [...lines.slice(0, at + 1), added, ...lines.slice(at + 1)]);
}

const changeLine = (
  exercise: LiveExercise,
  place: SetPlace,
  change: (line: LiveSet) => LiveSet,
): LiveExercise => ({
  ...exercise,
  lines: exercise.lines.map((line) => (samePlace(line, place) ? change(line) : line)),
});

/** Cardio details laid over those a set has; a null takes its field off. */
function detailsWith(had: object | null, given: object): object | null {
  const left = Object.entries({ ...had, ...given }).filter(([, value]) => value != null);
  return left.length === 0 ? null : Object.fromEntries(left);
}

/**
 * A drop set starts from the set before it, so its tip is out of date once that one changes. Until
 * the server says it anew, the load is carried over here (`carriedWeight`).
 */
function withoutDerived(exercise: LiveExercise, { type }: SetPlace): LiveExercise {
  if (type === 'warmup') return exercise;
  const lines = exercise.lines.map((line) =>
    isExtension(line) && line.tip ? { ...line, tip: null } : line,
  );
  return { ...exercise, lines };
}

function logged(exercise: LiveExercise, change: Of<'log_set'>, id: string): LiveExercise {
  const known = lineAt(exercise, change) ? exercise : withLine(exercise, change);
  const { weight = null, weight_text = null, reps = null } = change.values;
  const { seconds = null, meters = null, rir = null, cardio } = change.values;
  const at = change.at ?? new Date().toISOString();
  const open = changeLine({ ...known, skipped: false }, change, (line) => ({
    ...line,
    logged: {
      ...(line.logged ?? {
        ...{ id, type: line.type, set_index: line.set_index, logged_at: at },
        ...{ rest_seconds_actual: null, modified_at: null, cardio: null },
      }),
      ...{ weight, weight_text, reps, seconds, meters, rir },
      ...(cardio && { cardio: detailsWith(line.logged?.cardio ?? null, cardio) }),
    } as LiveSet['logged'],
  }));
  return withoutDerived(open, change);
}

/** Takes a set out; the sets after it keep their places, as in the app. */
function removed(exercise: LiveExercise, change: Of<'remove_set'>): LiveExercise {
  const taken = lineAt(exercise, change);
  if (!taken) return exercise;
  const without = withLines(
    exercise,
    exercise.lines.filter((line) => line !== taken),
  );
  // One added at the end leaves no trace: its place is the next one's to take.
  if (taken.extra && nextIndex(exercise, change.type) === change.set_index + 1) return without;
  const out = exercise.removed_sets[change.type] ?? [];
  return {
    ...without,
    removed_sets: { ...exercise.removed_sets, [change.type]: [...out, change.set_index] },
  };
}

/** Forgets what was logged; an exercise added beside the plan keeps its sets. */
function emptied(exercise: LiveExercise): LiveExercise {
  const isAdded = exercise.slot_id === null;
  const lines = exercise.lines
    .filter((line) => isAdded || !line.extra)
    .map((line) => ({ ...line, logged: null }));
  return { ...withLines(exercise, lines), skipped: false, completed_at: null };
}

/** A change of the training itself, not a note. */
type PendingTraining = PendingChange & { change: Exclude<SheetChange, NoteChange> };

const isTraining = (pending: PendingChange): pending is PendingTraining =>
  !isNoteChange(pending.change);

function changed(exercise: LiveExercise, { change, id }: PendingTraining): LiveExercise {
  switch (change.kind) {
    case 'log_set':
      return logged(exercise, change, id);
    case 'unlog_set':
      return changeLine(
        withoutDerived({ ...exercise, completed_at: null }, change),
        change,
        (line) => ({ ...line, logged: null }),
      );
    case 'add_set':
      return lineAt(exercise, change) ? exercise : withLine(exercise, change);
    case 'remove_set':
      return removed(exercise, change);
    case 'rest_taken':
      return changeLine(exercise, change, (line) =>
        line.logged === null
          ? line
          : { ...line, logged: { ...line.logged, rest_seconds_actual: change.seconds } },
      );
    case 'skip_exercise':
      return { ...exercise, skipped: change.skipped };
    case 'complete_exercise':
      return { ...exercise, completed_at: change.completed ? (change.at ?? null) : null };
    case 'reset_exercise':
      return emptied(exercise);
    case 'edit_slot':
      return replanned(exercise, change.slot);
    default:
      return exercise;
  }
}

/** By place; what the order does not name stays after what it names. */
function ordered(exercises: readonly LiveExercise[], places: readonly string[]): LiveExercise[] {
  const rank = (exercise: LiveExercise) => {
    const at = places.indexOf(exercise.place);
    return at < 0 ? places.length : at;
  };
  return [...exercises].sort((a, b) => rank(a) - rank(b));
}

const isIn = (
  exercise: LiveExercise,
  change: { exercise_id: string; slot_id?: string | null },
): boolean =>
  exercise.exercise_id === change.exercise_id && exercise.slot_id === (change.slot_id ?? null);

function applied(exercises: readonly LiveExercise[], pending: PendingTraining): LiveExercise[] {
  const { change, added } = pending;
  if (change.kind === 'order_exercises') return ordered(exercises, change.places);
  // The sets it brings back are the server's word.
  if (change.kind === 'undo_readiness') return [...exercises];
  if (change.kind === 'reset_workout')
    return exercises.filter(({ slot }) => slot !== null).map(emptied);
  if (change.kind === 'remove_exercise') return exercises.filter((each) => !isIn(each, change));
  if (change.kind === 'add_exercise') {
    const isThere = exercises.some((each) => each.key === added?.key);
    return added === undefined || isThere ? [...exercises] : [...exercises, added];
  }
  if (change.kind === 'swap_exercise')
    return added === undefined ? [...exercises] : swappedIn(exercises, change.slot_id, added);
  return exercises.map((each) => (isIn(each, change) ? changed(each, pending) : each));
}

export function withPending(workout: LiveWorkout, pending: readonly PendingChange[]): LiveWorkout {
  if (pending.length === 0) return workout;
  const trained = {
    ...workout,
    exercises: pending.filter(isTraining).reduce(applied, workout.exercises),
  };
  // Notes stand on the exercises there are in the end; no other change touches them.
  const { exercises, note } = pending.reduce(
    (now, { change }) => (isNoteChange(change) ? noted(now, change) : now),
    trained,
  );
  const { done, total } = progressOf(exercises);
  // Logging a set goes on with a paused workout.
  const resumed = pending.some(({ change }) => change.kind === 'log_set');
  return {
    ...workout,
    ...(resumed && { paused_at: null }),
    ...(pending.some(({ change }) => change.kind === 'undo_readiness') && { readiness: null }),
    ...{ note, exercises, done_sets: done, total_sets: total },
  };
}

/** Sets an added exercise starts with until the server says how many were done last time. */
const FIRST_SETS = 3;

/** An exercise just added, as it shows until the server lays it out. */
export function addedExercise(
  exercise: Pick<Exercise, 'id' | 'name' | 'equipment' | 'primary_muscles' | 'input_mode'>,
  slotId: string | null,
): LiveExercise {
  const inputMode = exercise.input_mode === 'distance' ? 'distance' : 'numeric';
  const count = inputMode === 'distance' ? 1 : FIRST_SETS;
  const key = `${slotId ?? ''}/${exercise.id}`;
  return {
    ...{ key, place: slotId ?? key, exercise_id: exercise.id, slot_id: slotId },
    slot: slotId === null ? null : { id: slotId, exercise: exercise.id },
    ...{ name: exercise.name, equipment: exercise.equipment },
    primary_muscles: exercise.primary_muscles,
    ...{ input_mode: inputMode, bodyweight: false, bar: null, choices: null, technique: null },
    ...{
      skipped: false,
      completed_at: null,
      swapped: false,
      removable: true,
      lasting: null,
      best_weight: null,
      counts_from: null,
      week_before: null,
      guide: null,
      percent_load: null,
      notes: [],
    },
    ...{ easy_week: null, effort_limit: null, break_days: null, progression: null },
    ...{ extra_sets: {}, removed_sets: {} },
    lines: Array.from({ length: count }, (_, index) => ({
      ...{ type: 'working', set_index: index, extra: slotId === null, removable: count > 1 },
      ...{ planned: null, logged: null, previous: null, suggested: null, tip: null },
    })) as LiveSet[],
  };
}
