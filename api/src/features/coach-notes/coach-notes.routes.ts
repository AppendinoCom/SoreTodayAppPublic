import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentActor } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import type { CoachNotesService } from './coach-notes.service.js';

export const coachNoteResource = z
  .object({
    id: z.uuid(),
    body: z.string(),
    created_at: z.string(),
    updated_at: z.string(),
  })
  .meta({ id: 'CoachClientNote' });

const noteBody = z
  .object({ body: z.string().trim().min(1).max(4000) })
  .meta({ id: 'CoachClientNoteText' });
const clientParams = z.object({ clientId: z.uuid() });
const noteParams = clientParams.extend({ noteId: z.uuid() });
const base = { tags: ['coaching'], security };
const errors = { ...authErrors, 404: problemSchema };

function registerList(app: FastifyInstance, service: CoachNotesService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/coach/clients/:clientId/notes',
    {
      onRequest: [app.auth('read'), app.requires('coach')],
      schema: {
        ...base,
        operationId: 'listCoachClientNotes',
        summary: 'Private notes about a client, newest first; only the coach sees them',
        params: clientParams,
        response: { 200: z.object({ notes: z.array(coachNoteResource) }), ...errors },
      },
    },
    async (request) => ({
      notes: await service.list(currentActor(request).id, request.params.clientId),
    }),
  );
  typed.post(
    '/v1/coach/clients/:clientId/notes',
    {
      onRequest: [app.auth('write'), app.requires('coach')],
      schema: {
        ...base,
        operationId: 'addCoachClientNote',
        summary: 'Keep a private note about a client',
        params: clientParams,
        body: noteBody,
        response: { 201: coachNoteResource, ...errors },
      },
    },
    async (request, reply) =>
      reply
        .status(201)
        .send(
          await service.add(currentActor(request).id, request.params.clientId, request.body.body),
        ),
  );
}

function registerChanges(app: FastifyInstance, service: CoachNotesService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('coach')] };
  typed.patch(
    '/v1/coach/clients/:clientId/notes/:noteId',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'changeCoachClientNote',
        summary: 'Change a private note about a client',
        params: noteParams,
        body: noteBody,
        response: { 200: coachNoteResource, ...errors },
      },
    },
    (request) =>
      service.change(
        currentActor(request).id,
        request.params.clientId,
        request.params.noteId,
        request.body.body,
      ),
  );
  typed.delete(
    '/v1/coach/clients/:clientId/notes/:noteId',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'deleteCoachClientNote',
        summary: 'Delete a private note about a client',
        params: noteParams,
        response: { 204: z.null(), ...errors },
      },
    },
    async (request, reply) => {
      await service.remove(
        currentActor(request).id,
        request.params.clientId,
        request.params.noteId,
      );
      return reply.status(204).send(null);
    },
  );
}

export function registerCoachNotesRoutes(app: FastifyInstance, service: CoachNotesService): void {
  registerList(app, service);
  registerChanges(app, service);
}
