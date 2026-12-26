import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { isEquipmentId } from '../../engine/library/exercise-finder.js';
import { MUSCLE_VOCABULARY } from '../../engine/stats/muscles.js';
import { movementId, rowId } from '../../model/primitives.js';
import { exerciseDetailResource, exerciseResource } from '../../model/resources.js';
import type { ExercisesService } from './exercises.service.js';

const catalogEntry = z
  .object({
    id: rowId.describe('`lib.<id>` for an exercise of the bundled library'),
    name: z.string(),
    primary_muscles: z.array(z.string()),
    secondary_muscles: z.array(z.string()),
    equipment: z.array(z.string()),
    source: z.enum(['library', 'program', 'own']),
    is_archived: z.boolean(),
    input_mode: z
      .string()
      .nullable()
      .describe(
        'How its sets are recorded: numeric, text, time, distance; null is weight and reps',
      ),
    library_id: z
      .string()
      .nullable()
      .describe('The library exercise it is or is paired with; `-` when the lifter unpaired it'),
  })
  .meta({ id: 'CatalogExercise' });

/** A field of /v1 with nothing to say any more. */
const gone = z.null().meta({ deprecated: true, description: 'Always null' });

const pictured = catalogEntry
  .extend({
    note: z.string().nullable(),
    video_url: z.string().nullable(),
    substitution_ids: z.array(z.string()).describe('Its usual alternatives'),
    movement_id: movementId,
    thumbnail_url: z.string().nullable().describe('A small still of its YouTube video'),
    image_url: gone,
    animation_url: gone,
    similar_exercise: gone,
  })
  .meta({
    id: 'PicturedExercise',
    description:
      'An exercise with the still of its video. How it moves the app and the web draw themselves.',
  });

const searchQuery = z
  .object({
    q: z.string().trim().min(1).max(100).optional().describe('Words of the name, in any order'),
    muscle: z
      .enum(MUSCLE_VOCABULARY)
      .optional()
      .describe('What it trains first; Back, Shoulders and Legs stand for every muscle of them'),
    equipment: z
      .string()
      .refine(isEquipmentId, 'Not an id of the equipment')
      .optional()
      .describe(
        'What it is done on: an id of `GET /v1/gyms/equipment` (`leg-press`) or a word exercises ' +
          'list (`machine`)',
      ),
    limit: z.coerce.number().int().min(1).max(50).default(10),
  })
  .refine((asked) => (asked.q ?? asked.muscle ?? asked.equipment) !== undefined, {
    message: 'Give q, muscle or equipment',
  });

function registerReadRoutes(app: FastifyInstance, service: ExercisesService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { onRequest: [app.auth('read'), app.requires('sync')] };

  typed.get(
    '/v1/exercises',
    {
      ...base,
      schema: {
        tags: ['exercises'],
        operationId: 'listExercises',
        summary:
          "The lifter's own exercises and the ones they changed; the bundled library is in the app",
        security,
        response: { 200: z.object({ exercises: z.array(exerciseResource) }), ...authErrors },
      },
    },
    async (request) => ({ exercises: await service.list(currentUser(request).id) }),
  );

  typed.get(
    '/v1/exercises/search',
    {
      ...base,
      schema: {
        tags: ['exercises'],
        operationId: 'searchExercises',
        summary:
          "Find exercises by name, muscle or equipment among the lifter's and the bundled library's",
        security,
        querystring: searchQuery,
        response: { 200: z.object({ exercises: z.array(catalogEntry) }), ...authErrors },
      },
    },
    async (request) => {
      const { q: words, limit, ...wish } = request.query;
      return {
        exercises: await service.search(currentUser(request).id, { words, ...wish }, limit),
      };
    },
  );

  typed.get(
    '/v1/exercises/catalog',
    {
      ...base,
      schema: {
        tags: ['exercises'],
        operationId: 'listExerciseCatalog',
        summary: "Every exercise the lifter can pick: their own over the bundled library's",
        security,
        response: { 200: z.object({ exercises: z.array(pictured) }), ...authErrors },
      },
    },
    async (request) => ({ exercises: await service.catalog(currentUser(request).id) }),
  );
}

export function registerExercisesRoutes(app: FastifyInstance, service: ExercisesService): void {
  registerReadRoutes(app, service);
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/exercises/:id',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        tags: ['exercises'],
        operationId: 'getExercise',
        summary:
          'One exercise with its steps and where its progress counts from; of the library too',
        security,
        params: z.object({ id: rowId }),
        response: { 200: exerciseDetailResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => {
      const exercise = await service.get(currentUser(request).id, request.params.id);
      if (exercise === null) throw new ApiError(404, 'not_found', 'No such exercise');
      return exercise;
    },
  );
}
