import type { Database } from '../../db/database.js';
import { ApiError } from '../../plugins/api-error.js';

/** A coach's private note about a client; the client never sees it. */
export interface CoachNoteView {
  id: string;
  body: string;
  created_at: string;
  updated_at: string;
}

export interface CoachNotesService {
  list(coachId: string, clientId: string): Promise<CoachNoteView[]>;
  add(coachId: string, clientId: string, body: string): Promise<CoachNoteView>;
  change(coachId: string, clientId: string, noteId: string, body: string): Promise<CoachNoteView>;
  remove(coachId: string, clientId: string, noteId: string): Promise<void>;
}

export interface CoachNotesDeps {
  db: Database;
  now: () => Date;
  newId: () => string;
  /** Whether the coach has an active link with the client. */
  isCoachOf: (coachId: string, clientId: string) => Promise<boolean>;
}

const columns = ['id', 'body', 'created_at', 'updated_at'] as const;
const noSuchNote = () => new ApiError(404, 'not_found', 'No such note');

export function createCoachNotesService(deps: CoachNotesDeps): CoachNotesService {
  const { db } = deps;
  const checked = async (coachId: string, clientId: string) => {
    if (!(await deps.isCoachOf(coachId, clientId)))
      throw new ApiError(404, 'not_found', 'No active client with this id');
  };
  const pair = (coachId: string, clientId: string) =>
    db
      .selectFrom('coach_client_notes')
      .select(columns)
      .where('coach_user_id', '=', coachId)
      .where('client_user_id', '=', clientId);
  return {
    async list(coachId, clientId) {
      await checked(coachId, clientId);
      return pair(coachId, clientId).orderBy('created_at', 'desc').execute();
    },
    async add(coachId, clientId, body) {
      await checked(coachId, clientId);
      const at = deps.now().toISOString();
      return db
        .insertInto('coach_client_notes')
        .values({
          id: deps.newId(),
          coach_user_id: coachId,
          client_user_id: clientId,
          body: body.trim(),
          created_at: at,
          updated_at: at,
        })
        .returning(columns)
        .executeTakeFirstOrThrow();
    },
    async change(coachId, clientId, noteId, body) {
      await checked(coachId, clientId);
      const row = await db
        .updateTable('coach_client_notes')
        .set({ body: body.trim(), updated_at: deps.now().toISOString() })
        .where('id', '=', noteId)
        .where('coach_user_id', '=', coachId)
        .where('client_user_id', '=', clientId)
        .returning(columns)
        .executeTakeFirst();
      if (row === undefined) throw noSuchNote();
      return row;
    },
    async remove(coachId, clientId, noteId) {
      await checked(coachId, clientId);
      const result = await db
        .deleteFrom('coach_client_notes')
        .where('id', '=', noteId)
        .where('coach_user_id', '=', coachId)
        .where('client_user_id', '=', clientId)
        .executeTakeFirst();
      if (result.numDeletedRows === 0n) throw noSuchNote();
    },
  };
}
