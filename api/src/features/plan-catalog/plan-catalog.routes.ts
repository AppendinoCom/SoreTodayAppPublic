import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { rowId } from '../../model/primitives.js';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import {
  catalogPlanDetail,
  catalogPlanResource,
  catalogQuery,
  planAddBody,
  planAddedResource,
} from './plan-catalog.schemas.js';
import type { PlanCatalogService } from './plan-catalog.service.js';

const params = z.object({ id: rowId });
const base = { tags: ['catalog'], security };

/** Null is a plan that is not there or not for this lifter; the answer does not say which. */
function found<T>(answer: T | null): T {
  if (answer === null) throw new ApiError(404, 'not_found', 'No such ready-made plan');
  return answer;
}

function registerReads(app: FastifyInstance, service: PlanCatalogService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const read = { onRequest: [app.auth('read'), app.requires('sync')] };
  typed.get(
    '/v1/catalog/plans',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'listCatalogPlans',
        summary:
          'Ready-made programs, folders of routines and starter routines, and which of them the lifter has',
        querystring: catalogQuery,
        response: { 200: z.object({ plans: z.array(catalogPlanResource) }), ...authErrors },
      },
    },
    async (request) => {
      const { q, type, days, level, audience } = request.query;
      const filter = { query: q, types: type, days, levels: level, audience };
      return { plans: await service.list(currentUser(request).id, filter) };
    },
  );
  typed.get(
    '/v1/catalog/plans/:id',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'getCatalogPlan',
        summary: 'One ready-made plan with the days of one of its weeks',
        params,
        querystring: z.object({
          week: z.coerce.number().int().min(1).default(1).describe('The week to show, from 1'),
        }),
        response: { 200: catalogPlanDetail, ...authErrors, 404: problemSchema },
      },
    },
    async (request) =>
      found(await service.get(currentUser(request).id, request.params.id, request.query.week)),
  );
}

/** The ready-made programs and routines the app comes with (docs/PROGRAM_CATALOG.md). */
export function registerPlanCatalogRoutes(app: FastifyInstance, service: PlanCatalogService): void {
  registerReads(app, service);
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.post(
    '/v1/catalog/plans/:id/add',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'addCatalogPlan',
        summary: "Make a ready-made plan, or one routine of a folder, the lifter's own",
        description:
          'A program is added under its own id and once; asking again changes nothing and answers 200 with `already_owned`. A lifter who follows no program starts it at once. A folder, a starter program and a starter routine are added as a copy each time. Exercises the lifter has stay as they are, their notes too.',
        params,
        body: planAddBody,
        response: {
          200: planAddedResource,
          201: planAddedResource,
          ...{ ...authErrors, 404: problemSchema, 409: problemSchema },
        },
      },
    },
    async (request, reply) => {
      const { id } = request.params;
      const added = found(await service.add(currentUser(request).id, id, request.body?.routine));
      return reply.status(added.outcome === 'already_owned' ? 200 : 201).send(added);
    },
  );
}
