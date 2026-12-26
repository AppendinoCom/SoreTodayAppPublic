import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentActor } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { rowId } from '../../model/primitives.js';
import type { CopyCounts } from '../../engine/plan-file/plan-copy.js';

/**
 * A coach gives one of their own programs, some routines or a folder to several clients at once
 * (docs/adr/0005-coach-features.md): the coach's plan as a plan file, copied into each client's
 * account like any plan taken in. The copies are the clients' rows; a coach manages them.
 */
/** What goes into the plan file: as `PlanFileQuery` of sharing, wired in the composition root. */
interface PlanFileQuery {
  program?: string | undefined;
  routines?: string[] | undefined;
  folder?: string | undefined;
}

/** What one client got: as `PlanImportResult` of sharing. */
interface PlanImportResult extends CopyCounts {
  program_ids: string[];
  routine_ids: string[];
  folder_ids: string[];
}

export interface CoachAssignDeps {
  isCoachOf: (coachId: string, clientId: string) => Promise<boolean>;
  planFile: (userId: string, query: PlanFileQuery) => Promise<unknown>;
  importPlan: (userId: string, plan: unknown) => Promise<PlanImportResult>;
}

const assignBody = z
  .object({
    program: rowId.optional().describe("Id of one of the coach's programs"),
    routines: z.array(rowId).min(1).max(100).optional().describe("Ids of the coach's routines"),
    folder: rowId.optional().describe("Id of one of the coach's routine folders"),
    client_ids: z.array(z.uuid()).min(1).max(100).describe('User ids of active clients'),
  })
  .meta({ id: 'CoachAssignInput' });

const assignResult = z
  .object({
    results: z.array(
      z.object({
        client_user_id: z.uuid(),
        programs: z.number().int(),
        routines: z.number().int(),
        folders: z.number().int(),
        program_ids: z.array(z.string()),
        routine_ids: z.array(z.string()),
        folder_ids: z.array(z.string()),
      }),
    ),
  })
  .meta({ id: 'CoachAssignResult' });

export async function assignPlan(
  deps: CoachAssignDeps,
  coachId: string,
  input: z.output<typeof assignBody>,
) {
  for (const clientId of input.client_ids)
    if (!(await deps.isCoachOf(coachId, clientId)))
      throw new ApiError(404, 'not_found', `No active client ${clientId}`);
  const plan = await deps.planFile(coachId, {
    program: input.program,
    routines: input.routines,
    folder: input.folder,
  });
  const results = [];
  for (const clientId of [...new Set(input.client_ids)]) {
    const copied = await deps.importPlan(clientId, plan);
    results.push({
      client_user_id: clientId,
      programs: copied.programs,
      routines: copied.routines,
      folders: copied.folders,
      program_ids: copied.program_ids,
      routine_ids: copied.routine_ids,
      folder_ids: copied.folder_ids,
    });
  }
  return { results };
}

export function registerCoachAssignRoutes(app: FastifyInstance, deps: CoachAssignDeps): void {
  app.withTypeProvider<ZodTypeProvider>().post(
    '/v1/coach/assign',
    {
      onRequest: [app.auth('write'), app.requires('coach')],
      schema: {
        tags: ['coaching'],
        security,
        operationId: 'assignPlanToClients',
        summary: 'Give one of your programs, some routines or a folder to several clients at once',
        body: assignBody,
        response: { 200: assignResult, ...authErrors, 404: problemSchema },
      },
    },
    (request) => assignPlan(deps, currentActor(request).id, request.body),
  );
}
