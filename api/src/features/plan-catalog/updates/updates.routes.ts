import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { weeksIn } from '../../../engine/plan-update/plan.js';
import { PLAN_CHANGE_FIELDS } from '../../../engine/plan-update/program-changes.js';
import { PROGRAM_UPDATE_KINDS } from '../../../engine/plan-update/program-update.js';
import { rowId } from '../../../model/primitives.js';
import { ApiError } from '../../../plugins/api-error.js';
import { currentUser } from '../../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../../plugins/problem.schemas.js';
import type { PlannedUpdate, ProgramUpdatesService } from './updates.service.js';

const availableUpdate = z
  .object({
    program_id: rowId.describe("The lifter's copy"),
    plan_id: rowId.describe('The ready-made plan it is of'),
    version: z.string().describe('The newer version'),
    is_kept: z
      .boolean()
      .describe(
        'The lifter chose to keep their version when this one was offered (the setting `programUpdates.kept`); a version after it is offered again',
      ),
  })
  .meta({ id: 'AvailableProgramUpdate' });

const kind = z
  .enum(PROGRAM_UPDATE_KINDS)
  .describe(
    "`plain`: the lifter never changed the plan, it becomes the new version. `keepsEdits`: their changes stay, the rest is new. `losesEdits`: the two cannot be combined, updating replaces the lifter's changes",
  );
const weeks = z.array(z.number().int()).describe('Weeks from 1; 1 alone in a plan without weeks');
const values = z.array(z.union([z.string(), z.number(), z.null()]));

const programUpdate = z
  .object({
    program_id: rowId,
    name: z.string().describe("The name of the lifter's copy"),
    from_version: z.string().nullable(),
    version: z.string(),
    kind,
    can_choose: z.boolean().describe('Whether the changes can be taken exercise by exercise'),
    weeks: z.object({ from: z.number().int(), to: z.number().int() }),
    changes: z.array(
      z
        .object({
          field: z.enum(PLAN_CHANGE_FIELDS),
          slot_id: rowId,
          day_name: z.string(),
          exercise: z.string().describe('By name, as trained before the change'),
          weeks,
          from: values.describe(
            'What it said: one value a working set for reps, percent and effort (reps in reserve), null for a set without a target; the number of warm-ups; names of substitutions; one text otherwise, none where there is nothing to say',
          ),
          to: values,
        })
        .meta({ id: 'PlanChange' }),
    ),
    own: z
      .array(z.object({ slot_id: rowId, name: z.string(), day_name: z.string(), weeks }))
      .describe('Exercises the new version does not have; they stay unless named in `removed`'),
    new_videos: z.number().int().describe('How many exercises get another video'),
    renames: z.array(z.object({ from: z.string(), to: z.string() })),
  })
  .meta({ id: 'ProgramUpdate' });

const updateBody = z
  .object({
    agreed: kind,
    left: z
      .array(rowId)
      .max(2000)
      .default([])
      .describe('Slots that stay as they are: nothing the new version changes about them comes'),
    removed: z
      .array(rowId)
      .max(2000)
      .default([])
      .describe('Slots of `own` that go; one not named here stays'),
  })
  .meta({ id: 'ProgramUpdateChoice' });

export function programUpdateView({
  offer,
  facts: { program },
  update,
}: PlannedUpdate): z.output<typeof programUpdate> {
  const version = program.data.document['version'];
  return {
    program_id: program.id,
    name: program.data.name,
    from_version: typeof version === 'string' ? version : null,
    version: offer.version,
    kind: update.kind,
    can_choose: update.canChoose,
    weeks: {
      from: Math.max(1, program.data.document.weeks?.length ?? 0),
      to: weeksIn(update.plan).length,
    },
    changes: update.changes.map(({ slotId, dayName, ...change }) => ({
      ...change,
      ...{ slot_id: slotId, day_name: dayName },
    })),
    own: update.own.map(({ slotId, dayName, name, weeks: inWeeks }) => ({
      ...{ slot_id: slotId, name, day_name: dayName, weeks: inWeeks },
    })),
    new_videos: update.exercises.filter(({ from, to }) => from.video !== to.video).length,
    renames: update.renames,
  };
}

const params = z.object({ id: rowId });
const base = { tags: ['programs'], security };
const NO_UPDATE = 'No such program, or no newer version of it';

function found<T>(answer: T | null): T {
  if (answer === null) throw new ApiError(404, 'not_found', NO_UPDATE);
  return answer;
}

/** Newer versions of the ready-made programs the lifter has (docs/PROGRAM_CATALOG.md). */
export function registerProgramUpdatesRoutes(
  app: FastifyInstance,
  service: ProgramUpdatesService,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const read = { onRequest: [app.auth('read'), app.requires('sync')] };
  typed.get(
    '/v1/catalog/updates',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'listProgramUpdates',
        summary: 'The ready-made programs of the lifter a newer version is there for',
        response: { 200: z.object({ updates: z.array(availableUpdate) }), ...authErrors },
      },
    },
    async (request) => ({ updates: await service.list(currentUser(request).id) }),
  );
  typed.get(
    '/v1/programs/:id/update',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'previewProgramUpdate',
        summary: "What the newer version would change in the lifter's copy of a program",
        params,
        response: { 200: programUpdate, ...authErrors, 404: problemSchema },
      },
    },
    async (request) =>
      programUpdateView(found(await service.preview(currentUser(request).id, request.params.id))),
  );
  typed.post(
    '/v1/programs/:id/update',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'updateProgram',
        summary: 'Bring the newer version of a ready-made program in, with all or some of it',
        description:
          "Logged workouts, the lifter's notes, videos and swaps stay. Answers 409 `loses_edits` when the lifter's own changes would now be lost and they did not agree to that.",
        params,
        body: updateBody,
        response: {
          200: z.object({ program_id: rowId, name: z.string() }),
          ...{ ...authErrors, 404: problemSchema, 409: problemSchema },
        },
      },
    },
    async (request) =>
      found(await service.apply(currentUser(request).id, request.params.id, request.body)),
  );
}
