import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../../db/row-writer.js';
import type { UserTransaction } from '../../../db/user-scope.js';
import {
  noteIdOf,
  orderedNotes,
  placesToSave,
  type ProgramPlace,
} from '../../../engine/notes/exercise-notes.js';
import type { Instant } from '../../../engine/sync/instant.js';
import { decodeRow, type DecodedRow } from '../../../model/decode.js';
import type { ExerciseNoteResource } from '../../../model/exercise-note.js';
import { ROW_DATA, type RowDataOf } from '../../../model/rows.js';

/** The notes on exercises as they are stored, in the app's order, and how they are written. */

export interface StoredNote {
  id: string;
  exerciseId: string;
  createdAt: string;
  sortOrder: number | null;
  position: ProgramPlace | null;
  row: DecodedRow<'exercise_notes'>;
}

interface NotesWriter {
  writer: RowWriter;
  now: () => Date;
}

/** Who writes, on which exercise. */
export interface NotesOf {
  trx: UserTransaction;
  userId: string;
  exerciseId: string;
}

export interface NewNote {
  text: string;
  at: Instant;
  /** The place in the program of the workout it is written in. */
  position?: Pick<RowDataOf<'exercise_notes'>, 'program_id' | 'cycle' | 'week_number' | 'day_id'>;
}

export interface NotesStore {
  /** The notes on these exercises, those of each in the lifter's order. */
  of(trx: UserTransaction, exerciseIds: readonly string[]): Promise<StoredNote[]>;
  /** A new note goes first, so a workout shows it; sent twice it is written once. */
  add(on: NotesOf, note: NewNote): Promise<void>;
  /** Other words for a note; false when there is no such note. */
  rewrite(on: NotesOf, id: string, text: string, at: Instant): Promise<boolean>;
  /** False when there is no such note. */
  remove(on: NotesOf, id: string): Promise<boolean>;
  /** Puts the notes in this order; those it does not name stay after the others. */
  order(on: NotesOf, ids: readonly string[]): Promise<void>;
}

const placeOf = ({ program_id, cycle, week_number, day_id }: RowDataOf<'exercise_notes'>) =>
  program_id === null || cycle === null || week_number === null || day_id === null
    ? null
    : { programId: program_id, cycle, weekNumber: week_number, dayId: day_id };

const storedNote = (row: DecodedRow<'exercise_notes'>): StoredNote => ({
  ...{ id: row.id, row, exerciseId: row.data.exercise_id },
  ...{ createdAt: row.data.created_at, sortOrder: row.data.sort_order },
  position: placeOf(row.data),
});

export const noteView = ({ id, row: { data } }: StoredNote): ExerciseNoteResource => ({
  ...{ id, text: data.body, created_at: data.created_at, edited_at: data.edited_at },
  ...{ cycle: data.cycle, week_number: data.week_number },
});

async function notesOf(trx: UserTransaction, exerciseIds: readonly string[]) {
  if (exerciseIds.length === 0) return [];
  const rows = await trx
    .selectFrom('exercise_notes')
    .selectAll()
    .where('deleted_at', 'is', null)
    .where('exercise_id', 'in', [...exerciseIds])
    .execute();
  return orderedNotes(rows.map((row) => storedNote(decodeRow('exercise_notes', row))));
}

export function createNotesStore(deps: NotesWriter): NotesStore {
  const row = (note: StoredNote, change: Partial<RowDataOf<'exercise_notes'>>) =>
    liveRow(
      'exercise_notes',
      note.id,
      writeMoment(deps.now, note.row.updatedAt),
      ROW_DATA.exercise_notes.parse({ ...note.row.data, ...change }),
    );
  const placed = (ordered: readonly StoredNote[]) =>
    placesToSave(ordered).map(({ id, place }) =>
      row(
        ordered.find((note) => note.id === id)!,
        { sort_order: place },
      ),
    );
  const find = async ({ trx, exerciseId }: NotesOf, id: string) =>
    (await notesOf(trx, [exerciseId])).find((note) => note.id === id);
  return {
    of: notesOf,
    async add({ trx, userId, exerciseId }, { text, at, position }) {
      const id = noteIdOf(exerciseId, at);
      const others = await notesOf(trx, [exerciseId]);
      if (others.some((note) => note.id === id)) return;
      const data = ROW_DATA.exercise_notes.parse({
        ...{ exercise_id: exerciseId, body: text, created_at: at, edited_at: null },
        ...(position ?? { program_id: null, cycle: null, week_number: null, day_id: null }),
        sort_order: 0,
      });
      const moved = others.flatMap((note, index) =>
        note.sortOrder === index + 1 ? [] : [row(note, { sort_order: index + 1 })],
      );
      const added = liveRow('exercise_notes', id, writeMoment(deps.now), data);
      await writeThrough(deps.writer, trx, userId, [added, ...moved]);
    },
    async rewrite(on, id, text, at) {
      const note = await find(on, id);
      if (note === undefined) return false;
      if (note.row.data.body === text) return true;
      await writeThrough(deps.writer, on.trx, on.userId, [
        row(note, { body: text, edited_at: at }),
      ]);
      return true;
    },
    async remove(on, id) {
      const note = await find(on, id);
      if (note === undefined) return false;
      const at = writeMoment(deps.now, note.row.updatedAt);
      await writeThrough(deps.writer, on.trx, on.userId, [deletedRow('exercise_notes', id, at)]);
      return true;
    },
    async order({ trx, userId, exerciseId }, ids) {
      const stored = await notesOf(trx, [exerciseId]);
      const named = ids.flatMap((id) => stored.filter((note) => note.id === id));
      const rest = stored.filter((note) => !ids.includes(note.id));
      const rows = placed([...new Set(named), ...rest]);
      if (rows.length > 0) await writeThrough(deps.writer, trx, userId, rows);
    },
  };
}
