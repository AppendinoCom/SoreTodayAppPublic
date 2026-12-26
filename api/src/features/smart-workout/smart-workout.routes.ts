import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import {
  saveBody,
  saved,
  smartChangeBody,
  smartProposal,
  smartWish,
  smartWorkoutView,
  startBody,
  started,
  substitutes,
  substitutesBody,
} from './smart-workout.schemas.js';
import type { SmartWorkoutService } from './smart-workout.service.js';

const base = { tags: ['smart workout'], security };
const errors = { ...authErrors, 400: problemSchema, 404: problemSchema };

export function registerSmartWorkoutRoutes(
  app: FastifyInstance,
  service: SmartWorkoutService,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const read = { onRequest: [app.auth('read'), app.requires('sync')] };
  typed.post(
    '/v1/smart-workout',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'proposeSmartWorkout',
        summary:
          'Put a workout together for the gym, the time, the goal, recovery and the week; nothing is written',
        description:
          'The same wish on the same day gives the same workout; `shuffles` asks for another one. When today is already covered the workout is for the next lifting day, unless `again_today`.',
        body: smartWish,
        response: { 200: smartProposal, ...errors },
      },
    },
    (request) => service.propose(currentUser(request).id, request.body),
  );
  typed.post(
    '/v1/smart-workout/changes',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'changeSmartWorkout',
        summary: 'A proposed workout with one thing changed; nothing is written',
        body: smartChangeBody,
        response: { 200: smartWorkoutView, ...errors },
      },
    },
    (request) => service.change(currentUser(request).id, request.body.plan, request.body.change),
  );
  typed.post(
    '/v1/smart-workout/substitutes',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'listSmartWorkoutSubstitutes',
        summary: 'What could stand in for an exercise of a proposed workout, best first',
        body: substitutesBody,
        response: { 200: substitutes, ...errors },
      },
    },
    (request) =>
      service.substitutes(currentUser(request).id, request.body.plan, request.body.slot_id),
  );
  registerSmartWriteRoutes(app, service);
}

/** Beginning a proposed workout and keeping it as a routine. */
function registerSmartWriteRoutes(app: FastifyInstance, service: SmartWorkoutService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.post(
    '/v1/smart-workout/start',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'startSmartWorkout',
        summary: 'Start a proposed workout as it stands',
        body: startBody,
        response: { 201: started, ...errors, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const id = await service.start(currentUser(request).id, request.body);
      return reply.code(201).send({ workout_id: id });
    },
  );
  typed.post(
    '/v1/smart-workout/routine',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'saveSmartWorkout',
        summary: 'Keep a proposed workout as a routine',
        body: saveBody,
        response: { 201: saved, ...errors, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const id = await service.save(currentUser(request).id, request.body.plan);
      return reply.code(201).send({ routine_id: id });
    },
  );
}
