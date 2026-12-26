import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { planFileDocument, planImportBody, planImportResult } from './shares.schemas.js';
import type { PlanImportsService } from './plan-imports.service.js';

function imported(
  service: PlanImportsService,
  userId: string,
  { share, plan, legacy }: z.infer<typeof planImportBody>,
) {
  if ([share, plan, legacy].filter((given) => given !== undefined).length !== 1)
    throw new ApiError(400, 'invalid_plan_import', 'Send exactly one of share, plan and legacy');
  if (share !== undefined) return service.importShare(userId, share);
  if (legacy !== undefined) return service.importLegacy(userId, legacy);
  return service.importPlan(userId, plan);
}

/** Taking a plan into the account and writing one out (ADR 0004). */
export function registerPlanImportsRoutes(app: FastifyInstance, service: PlanImportsService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['sharing'], security };

  typed.post(
    '/v1/plan-imports',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'importPlan',
        summary:
          'Copy a share, a plan file or a program of SoreToday v2 into the account: programs, routines and folders, and the exercises it lacks',
        body: planImportBody,
        response: { 201: planImportResult, ...authErrors, 404: problemSchema, 409: problemSchema },
      },
    },
    async (request, reply) => {
      const result = await imported(service, currentUser(request).id, request.body);
      return reply.status(201).send(result);
    },
  );

  typed.get(
    '/v1/plan-file',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getPlanFile',
        summary: 'A plan file of a program, some routines or a folder, as the app shares one',
        querystring: z.object({
          program: z.string().optional(),
          routines: z.string().optional().describe('Routine ids separated by commas'),
          folder: z.string().optional(),
        }),
        response: { 200: planFileDocument, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const { program, routines, folder } = request.query;
      return service.planFile(currentUser(request).id, {
        program,
        folder,
        routines: routines
          ?.split(',')
          .map((id) => id.trim())
          .filter((id) => id !== ''),
      });
    },
  );
}
