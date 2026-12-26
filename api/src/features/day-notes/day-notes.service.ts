import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope } from '../../db/user-scope.js';
import { flat } from '../../model/resources.js';
import { ROW_DATA } from '../../model/rows.js';
import type { DayNotesRepository } from './day-notes.repository.js';

/** A coach's note for a day as the API shows it. */
export type DayNoteView = ReturnType<typeof flat<'day_notes'>>;

export interface DayNoteInput {
  day: string;
  planned_session_id?: string | null | undefined;
  body: string;
}

/** Who writes a note: the coach, by user id, and the name the client sees. */
export interface DayNoteAuthor {
  id: string;
  name: string | null;
}

export interface DayNotesService {
  between(ownerId: string, from: string, to: string): Promise<DayNoteView[]>;
  /** Writes a note into the client's account; a new text clears the client's read mark. */
  put(
    ownerId: string,
    author: DayNoteAuthor,
    id: string,
    input: DayNoteInput,
  ): Promise<{ note: DayNoteView; created: boolean }>;
  remove(ownerId: string, id: string): Promise<boolean>;
  /** The client marks the note read; `null` when there is no such note. */
  markRead(ownerId: string, id: string): Promise<DayNoteView | null>;
}

export interface DayNotesDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: DayNotesRepository;
  now: () => Date;
}

export function createDayNotesService(deps: DayNotesDeps): DayNotesService {
  const { scope, repository, writer } = deps;
  const stored = async (trx: Parameters<DayNotesRepository['get']>[0], id: string) => {
    const row = await repository.get(trx, id);
    if (row === null) throw new Error('A day note was not stored');
    return flat(row);
  };
  return {
    between: (ownerId, from, to) =>
      scope(ownerId, async (trx) => (await repository.between(trx, from, to)).map(flat)),
    put: (ownerId, author, id, input) =>
      scope(ownerId, async (trx) => {
        const existing = await repository.get(trx, id);
        const at = writeMoment(deps.now, ...(existing ? [existing.updatedAt] : []));
        const body = input.body.trim();
        const same = existing !== null && existing.data.body === body;
        const data = ROW_DATA.day_notes.parse({
          day: input.day,
          planned_session_id: input.planned_session_id ?? null,
          body,
          author_id: author.id,
          author_name: author.name,
          written_at: same ? existing.data.written_at : at,
          read_at: same ? existing.data.read_at : null,
        });
        await writeThrough(writer, trx, ownerId, [liveRow('day_notes', id, at, data)]);
        return { note: await stored(trx, id), created: existing === null };
      }),
    remove: (ownerId, id) =>
      scope(ownerId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return false;
        await writeThrough(writer, trx, ownerId, [
          deletedRow('day_notes', id, writeMoment(deps.now, row.updatedAt)),
        ]);
        return true;
      }),
    markRead: (ownerId, id) =>
      scope(ownerId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return null;
        if (row.data.read_at !== null) return flat(row);
        const at = writeMoment(deps.now, row.updatedAt);
        await writeThrough(writer, trx, ownerId, [
          liveRow('day_notes', id, at, { ...row.data, read_at: at }),
        ]);
        return stored(trx, id);
      }),
  };
}
