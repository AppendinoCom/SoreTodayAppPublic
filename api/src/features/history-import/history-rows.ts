import { deletedRow, liveRow, writeMoment } from '../../db/row-writer.js';
import type {
  ImportedNote,
  ImportedSet,
  ImportedWorkout,
} from '../../engine/import/convert-history.js';
import type { NewExercise } from '../../engine/import/resolve-names.js';
import { noteIdOf } from '../../engine/notes/exercise-notes.js';
import type { Collection } from '../../engine/sync/collections.js';
import { instantOf } from '../../engine/sync/instant.js';
import { jsonEqual } from '../../engine/sync/json-equal.js';
import type { IncomingRow } from '../../engine/sync/rows.js';
import { cardioDetails, ROW_DATA, type RowDataOf } from '../../model/rows.js';
import type { DecodedRow } from '../../model/decode.js';
import type { StoredWorkout } from './history-import.repository.js';

/**
 * The rows an import writes, against what an earlier import left: rows that are as the file has
 * them are not written again, and none is written beside one that stands in its place.
 */

export interface RowsContext {
  now: () => Date;
  newId: () => string;
}

/** A row as the file has it; nothing when `stored` is the same and still there. */
export function changed<C extends Collection>(
  { now }: RowsContext,
  collection: C,
  id: string,
  data: Record<string, unknown>,
  stored?: DecodedRow<C>,
): IncomingRow[] {
  const parsed = ROW_DATA[collection].parse(data) as RowDataOf<C>;
  if (stored && !stored.deleted && jsonEqual(stored.data, parsed)) return [];
  const at = stored ? writeMoment(now, stored.updatedAt) : writeMoment(now);
  return [liveRow(collection, id, at, parsed)];
}

const instantAt = (moment: number) => instantOf(new Date(moment));

/** The details the row can hold; one off its scale is left out rather than failing the file. */
function cardioOf(cardio: ImportedSet['cardio']): Record<string, unknown> | null {
  if (cardio === null) return null;
  const kept = Object.entries(cardio).filter(
    ([key, value]) => cardioDetails.safeParse({ [key]: value }).success,
  );
  return kept.length === 0 ? null : Object.fromEntries(kept);
}

/** The largest whole number the database keeps; more than that was never lifted. */
const MAX_WHOLE = 2_147_483_647;
export const whole = (value: number | null) => (value !== null && value > MAX_WHOLE ? null : value);

/** A set as a file has it: its place in the exercise and what the row says of it. */
export interface WantedSet {
  type: string;
  index: number;
  data: Record<string, unknown>;
}

export interface WantedExercise {
  /** What tells it from the others of the workout, also in the rows of an earlier import. */
  key: string;
  /** The id its row gets when it is new and the id is free. */
  id: string;
  data: Record<string, unknown>;
  sets: WantedSet[];
}

/** A workout as a file has it. */
export interface WantedWorkout {
  id: string;
  data: Record<string, unknown>;
  exercises: WantedExercise[];
}

const wantedSet = (set: ImportedSet, loggedAt: number): WantedSet => ({
  ...{ type: set.type, index: set.index },
  data: {
    weight: set.weight,
    weight_text: set.weightText?.slice(0, 200) ?? null,
    reps: whole(set.reps),
    seconds: whole(set.seconds),
    rir: set.rir,
    rest_seconds_actual: whole(set.restSeconds),
    meters: set.meters,
    cardio: cardioOf(set.cardio),
    logged_at: instantAt(loggedAt),
    modified_at: null,
  },
});

type StoredSets = StoredWorkout['exercises'][number]['sets'];
const placeOf = (type: string, index: number) => `${type}.${index}`;

function setRows(
  context: RowsContext,
  { sets }: WantedExercise,
  rowId: string,
  stored: StoredSets,
): IncomingRow[] {
  const byPlace = new Map(stored.map((s) => [placeOf(s.data.type, s.data.set_index), s]));
  const taken = new Set(stored.map(({ id }) => id));
  const kept = new Set<string>();
  const rows = sets.flatMap(({ type, index, data }) => {
    const place = placeOf(type, index);
    const known = byPlace.get(place);
    if (known) kept.add(known.id);
    const usual = `${rowId}.${place}`;
    const id = known?.id ?? (taken.has(usual) ? context.newId() : usual);
    const row = { ...data, workout_exercise_id: rowId, type, set_index: index };
    return changed(context, 'logged_sets', id, row, known);
  });
  const gone = stored.filter(({ id }) => !kept.has(id));
  return [...rows, ...gone.map((set) => deletion(context, set))];
}

const deletion = ({ now }: RowsContext, { collection, id, updatedAt }: DecodedRow): IncomingRow =>
  deletedRow(collection, id, writeMoment(now, updatedAt));

/** Exercises of a deleted workout are hidden, not deleted: all of it has to be written again. */
const asDeleted = <C extends Collection>(row: DecodedRow<C>, isHidden: boolean): DecodedRow<C> =>
  isHidden ? { ...row, deleted: true } : row;

type StoredExercise = StoredWorkout['exercises'][number]['row'];

/**
 * Everything a workout of a file writes, its exercises and sets with it, beside what an earlier
 * import left. `keyOf`: the key of a stored exercise.
 */
export function mergedWorkout(
  context: RowsContext,
  wanted: WantedWorkout,
  stored: StoredWorkout | undefined,
  keyOf: (row: StoredExercise) => string | null,
): IncomingRow[] {
  const isHidden = stored?.row.deleted ?? false;
  const known = (stored?.exercises ?? []).map(({ row, sets }) => ({
    row: asDeleted(row, isHidden),
    sets: sets.map((set) => asDeleted(set, isHidden)),
  }));
  const byKey = new Map(known.map((exercise) => [keyOf(exercise.row), exercise]));
  const taken = new Set(known.map(({ row }) => row.id));
  const kept = new Set<string>();
  const exercises = wanted.exercises.flatMap((exercise, position) => {
    const before = byKey.get(exercise.key);
    if (before) kept.add(before.row.id);
    const rowId = before?.row.id ?? (taken.has(exercise.id) ? context.newId() : exercise.id);
    const data = { ...exercise.data, workout_id: wanted.id, position };
    return [
      ...changed(context, 'workout_exercises', rowId, data, before?.row),
      ...setRows(context, exercise, rowId, before?.sets ?? []),
    ];
  });
  const gone = known.filter(({ row }) => !kept.has(row.id));
  // What the file knows nothing about stays as the lifter left it, the note among it.
  const own = stored && !stored.row.deleted ? stored.row.data : {};
  return [
    ...changed(context, 'workouts', wanted.id, { ...own, ...wanted.data }, stored?.row),
    ...exercises,
    ...gone.map(({ row }) => deletion(context, row)),
  ];
}

/** Everything a workout of another app's file writes. */
export const workoutRows = (
  context: RowsContext,
  { id, startedAt, completedAt, plan, name, exercises }: ImportedWorkout,
  stored?: StoredWorkout,
): IncomingRow[] =>
  mergedWorkout(
    context,
    {
      id,
      data: {
        started_at: instantAt(startedAt),
        completed_at: instantAt(completedAt),
        ...{ plan, name: name?.slice(0, 20_000) ?? null },
      },
      exercises: exercises.map(({ slotId, exerciseId, sets }) => ({
        ...{ key: slotId, id: slotId, data: { slot_id: slotId, exercise_id: exerciseId } },
        sets: sets.map((set) => wantedSet(set, startedAt)),
      })),
    },
    stored,
    (row) => row.data.slot_id,
  );

/** An exercise of the lifter's own for a name nothing fits. */
export const exerciseRow = (
  context: RowsContext,
  exercise: NewExercise,
  stored?: DecodedRow<'exercises'>,
): IncomingRow[] =>
  changed(
    context,
    'exercises',
    exercise.id,
    {
      name: exercise.name.slice(0, 500),
      primary_muscles: exercise.primaryMuscles,
      equipment: exercise.equipment,
      input_mode: exercise.inputMode,
      source: 'own',
    },
    stored,
  );

export const importedNoteId = ({ exerciseId, createdAt }: ImportedNote): string =>
  noteIdOf(exerciseId, instantAt(createdAt));

/** A note of the file; where it is written already it keeps its place among the others. */
export const noteRow = (
  context: RowsContext,
  note: ImportedNote,
  stored?: DecodedRow<'exercise_notes'>,
): IncomingRow[] =>
  changed(
    context,
    'exercise_notes',
    importedNoteId(note),
    {
      ...(stored && !stored.deleted ? stored.data : {}),
      exercise_id: note.exerciseId,
      body: note.text.slice(0, 20_000),
      created_at: instantAt(note.createdAt),
      edited_at: null,
    },
    stored,
  );
