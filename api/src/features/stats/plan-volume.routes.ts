import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { programDocument } from '../../model/documents.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import type { StatsService } from './stats.service.js';

const muscleSets = z.object({
  muscle: z.string(),
  sets: z.number().describe('Sets as the weekly volume counts them'),
});

const planVolumeSchema = z
  .object({
    weeks: z.array(
      z.object({
        week_number: z.number().int().describe('From 1; a program without weeks has one'),
        kind: z.enum(['normal', 'intro', 'deload']),
        work_sets: z.number().int().describe('Every set but warm-ups'),
        muscles: z.array(muscleSets).describe('Most sets first'),
        days: z.array(
          z.object({
            day_id: z.string(),
            exercises: z.number().int(),
            work_sets: z.number().int(),
            minutes: z
              .number()
              .int()
              .describe('Roughly how long it takes, to five minutes, as the app says; 0 for rest'),
          }),
        ),
        drops: z
          .array(muscleSets.extend({ usual: z.number() }))
          .describe(
            'Muscles with at most 60 % of the sets the normal weeks before gave them on average (`usual`, at least 4); none in an intro or deload week',
          ),
      }),
    ),
  })
  .meta({ id: 'PlanVolume' });

const planVolumeBody = z.object({ document: programDocument }).meta({ id: 'PlanVolumeRequest' });

/** The sets a program asks for, also of a draft nobody saved. */
export function registerPlanVolumeRoute(app: FastifyInstance, service: StatsService): void {
  app.withTypeProvider<ZodTypeProvider>().post(
    '/v1/stats/plan-volume',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['stats'],
        operationId: 'planVolume',
        summary: 'Sets per muscle and length of the days a program document asks for, week by week',
        description:
          'Reads the document in the body and stores nothing, so an editor can ask about a draft. Sets are counted by the rule of the weekly volume of the log.',
        security,
        body: planVolumeBody,
        response: { 200: planVolumeSchema, ...authErrors },
      },
    },
    async (request) => {
      const weeks = await service.planVolume(currentUser(request).id, request.body.document);
      return {
        weeks: weeks.map((week) => ({
          week_number: week.weekNumber,
          kind: week.kind,
          work_sets: week.workSets,
          muscles: week.muscles.map(({ muscle, sets }) => ({ muscle, sets })),
          days: week.days.map((day) => ({
            day_id: day.dayId,
            exercises: day.exercises,
            work_sets: day.workSets,
            minutes: day.minutes,
          })),
          drops: week.drops,
        })),
      };
    },
  );
}
