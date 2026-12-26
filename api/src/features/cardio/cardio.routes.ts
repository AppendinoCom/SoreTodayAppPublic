import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { calendarDay, instant, rowId } from '../../model/primitives.js';
import { cardioDetails, cardioDetailsChange } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { CATALOGUE } from './cardio-catalogue.js';
import type { CardioLogService } from './cardio-log.js';
import { sessionFor } from './cardio-session.js';
import type { CardioSettingsService } from './cardio-settings.js';
import type { CardioWeekService } from './cardio-week.js';
import {
  catalogue,
  modality,
  sessionRequest,
  sessionView,
  settingsChange,
  settingsView,
  weekView,
} from './cardio.schemas.js';

const entryBody = z
  .object({
    activity: modality,
    name: z.string().trim().max(200).optional().describe('What another activity (`other`) was'),
    started_at: instant,
    seconds: z.number().int().min(1).max(86_400),
    meters: z.number().min(0).max(1_000_000).nullable().optional(),
    details: cardioDetails.nullable().optional(),
  })
  .meta({ id: 'NewCardioSession' });

const detailsBody = z
  .object({
    set_id: rowId
      .nullable()
      .optional()
      .describe('Only this set; without it the whole session, its totals on the last set'),
    details: cardioDetailsChange.describe(
      'A field left out keeps what the set has, null takes it off',
    ),
  })
  .meta({ id: 'CardioDetailsChange' });

const day = calendarDay.optional().describe("The lifter's day; today in UTC when left out");
const base = { tags: ['cardio'], security };
const reads = (app: FastifyInstance) => ({ onRequest: [app.auth('read'), app.requires('sync')] });
const writes = (app: FastifyInstance) => ({ onRequest: [app.auth('write'), app.requires('sync')] });

export interface CardioServices {
  cardioSettings: CardioSettingsService;
  cardioWeek: CardioWeekService;
  cardioLog: CardioLogService;
}

function sessionRoutes(app: FastifyInstance): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/cardio/catalogue',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'getCardioCatalogue',
        summary: 'The ways to do cardio, the templates of a session and what its blocks can be',
        response: { 200: catalogue, ...authErrors },
      },
    },
    async () => CATALOGUE,
  );
  typed.post(
    '/v1/cardio/session',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'buildCardioSession',
        summary: 'Work out a cardio session: its blocks, parts, length and what a slot stores',
        description:
          'Stores nothing. Start from a template, the blocks as edited, a slot of a plan or a planned activity; `add` and `move` change the blocks first. Put `sets` into the slot to save it.',
        body: sessionRequest,
        response: { 200: sessionView, ...authErrors },
      },
    },
    async (request) => sessionFor(request.body),
  );
}

function settingsRoutes(app: FastifyInstance, service: CardioSettingsService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/cardio/settings',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'getCardioSettings',
        summary: 'The cardio week the lifter wants, the activities they do and their heart zones',
        response: { 200: settingsView, ...authErrors },
      },
    },
    async (request) => service.get(currentUser(request).id),
  );
  typed.patch(
    '/v1/cardio/settings',
    {
      ...writes(app),
      schema: {
        ...base,
        operationId: 'changeCardioSettings',
        summary: 'Change the cardio settings; fields left out stay',
        body: settingsChange,
        response: { 200: settingsView, ...authErrors, 409: problemSchema },
      },
    },
    async (request) => service.change(currentUser(request).id, request.body),
  );
}

function weekRoutes(app: FastifyInstance, service: CardioWeekService, now: () => Date): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const today = () => now().toISOString().slice(0, 10);
  typed.get(
    '/v1/cardio/week',
    {
      ...reads(app),
      schema: {
        ...base,
        operationId: 'getCardioWeek',
        summary: "A week's cardio: the target, what is done, still planned and left",
        querystring: z.object({ day }),
        response: { 200: weekView, ...authErrors },
      },
    },
    async (request) => service.week(currentUser(request).id, request.query.day ?? today()),
  );
}

function logRoutes(app: FastifyInstance, service: CardioLogService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.post(
    '/v1/cardio/log',
    {
      ...writes(app),
      schema: {
        ...base,
        operationId: 'logCardio',
        summary: 'Log a cardio session done earlier as a finished workout',
        body: entryBody,
        response: { 201: z.object({ workout_id: rowId }), ...authErrors, 409: problemSchema },
      },
    },
    async (request, reply) =>
      reply.status(201).send(await service.add(currentUser(request).id, request.body)),
  );
  typed.patch(
    '/v1/workout-exercises/:id/cardio',
    {
      ...writes(app),
      schema: {
        ...base,
        operationId: 'addCardioDetails',
        summary: 'Add details (incline, heart rate, calories…) to a logged cardio exercise',
        params: z.object({ id: rowId }),
        body: detailsBody,
        response: { 204: z.null(), ...authErrors, 404: problemSchema, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const { set_id: setId, details } = request.body;
      const { id } = request.params;
      if (!(await service.addDetails(currentUser(request).id, id, setId ?? null, details)))
        throw new ApiError(404, 'not_found', 'No such exercise with a logged set');
      return reply.status(204).send(null);
    },
  );
}

export function registerCardioRoutes(
  app: FastifyInstance,
  services: CardioServices,
  now: () => Date,
): void {
  sessionRoutes(app);
  settingsRoutes(app, services.cardioSettings);
  weekRoutes(app, services.cardioWeek, now);
  logRoutes(app, services.cardioLog);
}
