import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import {
  EQUIPMENT_CATEGORIES,
  GYM_PRESETS,
  itemsInOrder,
  TRAVEL_NAMES,
} from '../../engine/gyms/equipment-catalogue.js';
import {
  USUAL_DUMBBELLS,
  USUAL_KETTLEBELLS,
  USUAL_STACK_RANGE,
} from '../../engine/loads/gym-loads.js';
import type { GymWeights } from '../../model/gym-weights.js';
import { rowId } from '../../model/primitives.js';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import type { GymNow } from './active-gym.js';
import type { GymWritesService } from './gym-writes.service.js';
import {
  equipmentCatalogue,
  gymChangeBody,
  gymChoiceBody,
  gymNowResource,
  gymResource,
  newGymBody,
  outOfReachResource,
} from './gyms.schemas.js';
import type { GymsService } from './gyms.service.js';

const base = { tags: ['gyms'], security };
const params = z.object({ id: rowId });
const writeErrors = { ...authErrors, 404: problemSchema, 409: problemSchema };

const CATALOGUE = {
  categories: EQUIPMENT_CATEGORIES.map((category) => ({ ...category })),
  presets: [...GYM_PRESETS],
  travel: Object.entries(TRAVEL_NAMES).map(([id, name]) => ({ id, name })),
  usual_weights: {
    dumbbells: USUAL_DUMBBELLS,
    kettlebells: USUAL_KETTLEBELLS,
    stack: USUAL_STACK_RANGE,
  },
};

const nowView = ({ gym, usualId, forToday, travel }: GymNow) => ({
  gym: gym && {
    id: gym.id,
    name: gym.name,
    items: itemsInOrder(gym.equipment),
    weights: gym.weights as GymWeights | null,
  },
  usual_gym_id: usualId,
  only_today: forToday,
  travel,
});

function found<T>(gym: T | null): T {
  if (gym === null) throw new ApiError(404, 'not_found', 'No such gym');
  return gym;
}

function registerReads(app: FastifyInstance, service: GymsService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const read = { onRequest: [app.auth('read'), app.requires('sync')] };
  typed.get(
    '/v1/gyms',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'listGyms',
        summary: "The lifter's gyms in their order; `GET /v1/gyms/active` is the one trained at",
        response: { 200: z.object({ gyms: z.array(gymResource) }), ...authErrors },
      },
    },
    async (request) => ({ gyms: await service.list(currentUser(request).id) }),
  );
  typed.get(
    '/v1/gyms/equipment',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'getEquipmentCatalogue',
        summary: 'What a gym can have: the items by category, ready-made lists and usual weights',
        response: { 200: equipmentCatalogue, ...authErrors },
      },
    },
    () => CATALOGUE,
  );
  typed.get(
    '/v1/gyms/active/out-of-reach',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'listExercisesOutOfReach',
        summary: 'The exercises the gym trained at now has no equipment for, and what it lacks',
        response: { 200: outOfReachResource, ...authErrors },
      },
    },
    async (request) => ({ exercises: await service.outOfReach(currentUser(request).id) }),
  );
}

function registerActive(
  app: FastifyInstance,
  service: GymsService,
  writes: GymWritesService,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/gyms/active',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getActiveGym',
        summary: 'Where the lifter trains now: weights, bands and swaps are chosen by this gym',
        response: { 200: gymNowResource, ...authErrors },
      },
    },
    async (request) => nowView(await service.now(currentUser(request).id)),
  );
  typed.put(
    '/v1/gyms/active',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'chooseGym',
        summary: 'Say where the lifter trains: usually, for today only, or on a day away',
        body: gymChoiceBody,
        response: { 200: gymNowResource, ...writeErrors },
      },
    },
    async (request) => nowView(found(await writes.choose(currentUser(request).id, request.body))),
  );
}

function registerWrites(app: FastifyInstance, writes: GymWritesService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.post(
    '/v1/gyms',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'createGym',
        summary: 'Create a gym after the others; the first one becomes the gym trained at',
        body: newGymBody,
        response: { 201: gymResource, ...writeErrors },
      },
    },
    async (request, reply) => {
      const created = await writes.create(currentUser(request).id, request.body);
      if (created === null) throw new ApiError(409, 'id_taken', 'A gym with this id exists');
      return reply.status(201).send(created);
    },
  );
  typed.patch(
    '/v1/gyms/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'changeGym',
        summary: 'Change the name, equipment, weights or note of a gym',
        params,
        body: gymChangeBody,
        response: { 200: gymResource, ...writeErrors },
      },
    },
    async (request) =>
      found(await writes.change(currentUser(request).id, request.params.id, request.body)),
  );
}

function registerCopyAndDelete(app: FastifyInstance, writes: GymWritesService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.post(
    '/v1/gyms/:id/duplicate',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'duplicateGym',
        summary: 'Copy a gym with its equipment, weights and note; the copy goes after the others',
        params,
        response: { 201: gymResource, ...writeErrors },
      },
    },
    async (request, reply) =>
      reply
        .status(201)
        .send(found(await writes.duplicate(currentUser(request).id, request.params.id))),
  );
  typed.delete(
    '/v1/gyms/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'deleteGym',
        summary:
          'Delete a gym; workouts and programs stay. When it was the usual gym, the first of the ' +
          'others takes its place',
        params,
        response: { 204: z.null(), ...writeErrors },
      },
    },
    async (request, reply) => {
      const isGone = await writes.remove(currentUser(request).id, request.params.id);
      found(isGone ? true : null);
      return reply.status(204).send(null);
    },
  );
}

export function registerGymsRoutes(
  app: FastifyInstance,
  service: GymsService,
  writes: GymWritesService,
): void {
  registerReads(app, service);
  registerActive(app, service, writes);
  registerWrites(app, writes);
  registerCopyAndDelete(app, writes);
}
