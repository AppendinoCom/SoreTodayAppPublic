import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { MAX_PLAN_RANGE_DAYS, planRange } from '../../engine/plan/plan-range.js';
import { ApiError } from '../../plugins/api-error.js';
import { actsForClient, currentActor, currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { calendarDay, rowId } from '../../model/primitives.js';
import { dayNoteResource } from '../../model/resources.js';
import type { DayNoteAuthor, DayNotesService } from './day-notes.service.js';

const noteBody = z
  .object({
    day: calendarDay.describe("The client's calendar day"),
    planned_session_id: rowId
      .nullable()
      .optional()
      .describe('A planned session of that day the note is about; left out for the whole day'),
    body: z.string().trim().min(1).max(2000),
  })
  .meta({ id: 'DayNotePut' });

const rangeQuery = z.object({
  from: calendarDay.describe('First day'),
  to: calendarDay.describe(`Last day, at most ${MAX_PLAN_RANGE_DAYS} days after from`),
});

const params = z.object({ id: rowId });
const base = { tags: ['plan'], security };
const noSuchNote = () => new ApiError(404, 'not_found', 'No such day note');

export interface DayNotesRouteDeps {
  service: DayNotesService;
  /** The coach as the client sees them on a note. */
  authorOf: (actorId: string) => Promise<DayNoteAuthor>;
}

function registerReads(app: FastifyInstance, { service }: DayNotesRouteDeps) {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/day-notes',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'listDayNotes',
        summary: "A coach's notes for the client's days, with when the client read each",
        querystring: rangeQuery,
        response: { 200: z.object({ notes: z.array(dayNoteResource) }), ...authErrors },
      },
    },
    async (request) => {
      const answer = planRange({ ...request.query, day: request.query.from });
      if (!answer.ok) throw new ApiError(400, answer.code, 'from and to make no valid range');
      const { from, to } = answer.range;
      return { notes: await service.between(currentUser(request).id, from, to) };
    },
  );
}

function coachOnly(request: Parameters<typeof actsForClient>[0]): void {
  if (!actsForClient(request))
    throw new ApiError(
      403,
      'coach_only',
      'Only a coach writes day notes, acting for a client (X-SoreToday-Client)',
    );
}

function registerCoachWrites(app: FastifyInstance, deps: DayNotesRouteDeps) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.put(
    '/v1/day-notes/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'putDayNote',
        summary: "Write a note for a client's day, or change it (the coach only)",
        params,
        body: noteBody,
        response: { 200: dayNoteResource, 201: dayNoteResource, ...authErrors, 409: problemSchema },
      },
    },
    async (request, reply) => {
      coachOnly(request);
      const author = await deps.authorOf(currentActor(request).id);
      const { note, created } = await deps.service.put(
        currentUser(request).id,
        author,
        request.params.id,
        request.body,
      );
      return reply.status(created ? 201 : 200).send(note);
    },
  );
  typed.delete(
    '/v1/day-notes/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'deleteDayNote',
        summary: "Take a note off a client's day (the coach only)",
        params,
        response: { 204: z.null(), ...authErrors, 404: problemSchema },
      },
    },
    async (request, reply) => {
      coachOnly(request);
      if (!(await deps.service.remove(currentUser(request).id, request.params.id)))
        throw noSuchNote();
      return reply.status(204).send(null);
    },
  );
}

function registerRead(app: FastifyInstance, { service }: DayNotesRouteDeps) {
  app.withTypeProvider<ZodTypeProvider>().post(
    '/v1/day-notes/:id/read',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'markDayNoteRead',
        summary: "Mark a coach's note read (the client only); the coach sees when",
        params,
        response: { 200: dayNoteResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      if (actsForClient(request))
        throw new ApiError(403, 'client_only', 'Only the client marks a note read');
      const note = await service.markRead(currentUser(request).id, request.params.id);
      if (note === null) throw noSuchNote();
      return note;
    },
  );
}

export function registerDayNotesRoutes(app: FastifyInstance, deps: DayNotesRouteDeps): void {
  registerReads(app, deps);
  registerCoachWrites(app, deps);
  registerRead(app, deps);
}
