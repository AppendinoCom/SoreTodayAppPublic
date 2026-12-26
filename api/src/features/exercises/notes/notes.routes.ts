import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import type { UserScope } from '../../../db/user-scope.js';
import { instantNow } from '../../../db/row-writer.js';
import { exerciseNoteResource, noteText } from '../../../model/exercise-note.js';
import { rowId } from '../../../model/primitives.js';
import { ApiError } from '../../../plugins/api-error.js';
import { currentUser } from '../../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../../plugins/problem.schemas.js';
import { noteView, type NotesOf, type NotesStore } from './notes.store.js';

const notes = z.object({ notes: z.array(exerciseNoteResource) });
const ofExercise = z.object({ id: rowId });
const ofNote = z.object({ id: rowId, noteId: rowId });
const base = { tags: ['exercises'], security };
const answers = { 200: notes, ...authErrors };
const found = { ...answers, 404: problemSchema };

export interface NotesRoutesDeps {
  scope: UserScope;
  store: NotesStore;
  now: () => Date;
}

/** Does the work and answers with the exercise's notes after it. */
const afterIn =
  ({ scope, store }: NotesRoutesDeps) =>
  (userId: string, exerciseId: string, work: (on: NotesOf) => Promise<unknown>) =>
    scope(userId, async (trx) => {
      if ((await work({ trx, userId, exerciseId })) === false)
        throw new ApiError(404, 'not_found', 'No such note');
      return { notes: (await store.of(trx, [exerciseId])).map(noteView) };
    });

/** The lifter's notes on an exercise; every write answers with all of them in their order. */
export function registerExerciseNotesRoutes(app: FastifyInstance, deps: NotesRoutesDeps) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const { store } = deps;
  const after = afterIn(deps);
  const read = { onRequest: [app.auth('read'), app.requires('sync')] };
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };

  typed.get(
    '/v1/exercises/:id/notes',
    {
      ...read,
      schema: {
        ...{ ...base, operationId: 'listExerciseNotes', params: ofExercise },
        summary: 'Your notes on an exercise; the first is the one a workout shows',
        response: answers,
      },
    },
    (request) => after(currentUser(request).id, request.params.id, () => Promise.resolve()),
  );

  typed.post(
    '/v1/exercises/:id/notes',
    {
      ...write,
      schema: {
        ...{ ...base, operationId: 'addExerciseNote', params: ofExercise },
        summary: 'Write a note on an exercise; it goes first',
        body: z.object({ text: noteText }),
        response: answers,
      },
    },
    (request) =>
      after(currentUser(request).id, request.params.id, (on) =>
        store.add(on, { text: request.body.text, at: instantNow(deps.now) }),
      ),
  );

  typed.put(
    '/v1/exercises/:id/notes/order',
    {
      ...write,
      schema: {
        ...{ ...base, operationId: 'orderExerciseNotes', params: ofExercise },
        summary: 'Put your notes on an exercise in another order',
        body: z.object({ ids: z.array(rowId).max(500) }),
        response: answers,
      },
    },
    (request) =>
      after(currentUser(request).id, request.params.id, (on) => store.order(on, request.body.ids)),
  );
  registerOneNoteRoutes(app, deps);
}

function registerOneNoteRoutes(app: FastifyInstance, deps: NotesRoutesDeps) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const { store } = deps;
  const after = afterIn(deps);
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };

  typed.patch(
    '/v1/exercises/:id/notes/:noteId',
    {
      ...write,
      schema: {
        ...{ ...base, operationId: 'updateExerciseNote', params: ofNote },
        summary: 'Rewrite a note on an exercise',
        body: z.object({ text: noteText }),
        response: found,
      },
    },
    (request) =>
      after(currentUser(request).id, request.params.id, (on) =>
        store.rewrite(on, request.params.noteId, request.body.text, instantNow(deps.now)),
      ),
  );

  typed.delete(
    '/v1/exercises/:id/notes/:noteId',
    {
      ...write,
      schema: {
        ...{ ...base, operationId: 'deleteExerciseNote', params: ofNote },
        summary: 'Delete a note on an exercise',
        response: found,
      },
    },
    (request) =>
      after(currentUser(request).id, request.params.id, (on) =>
        store.remove(on, request.params.noteId),
      ),
  );
}
