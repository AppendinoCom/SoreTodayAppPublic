import { z } from 'zod';
import { TRAVEL_NAMES } from '../../engine/gyms/equipment-catalogue.js';
import { gymWeights } from '../../model/gym-weights.js';
import { instant, rowId } from '../../model/primitives.js';
import { gymData } from '../../model/rows.js';

const itemIds = z.array(z.string().trim().min(1).max(200)).max(500);

export const gymResource = gymData
  .safeExtend({
    id: rowId,
    updated_at: instant,
    items: z
      .array(z.string())
      .describe(
        'The equipment as items of the catalogue, in its order: a word of an older gym stands for ' +
          'its items, an id this server does not know is left out',
      ),
  })
  .meta({ id: 'Gym' });

const fields = {
  equipment: itemIds.describe('Ids of `GET /v1/gyms/equipment`; an unknown id is kept as it is'),
  note: z.string().max(5000).nullable().describe('Null or blank for none'),
  weights: gymWeights
    .nullable()
    .describe('Which weights the gym has, replaced as a whole; null when it does not say'),
};
const gymName = z.string().trim().min(1).max(200);

export const newGymBody = z
  .object({
    id: rowId.optional().describe('Made by the server when left out'),
    name: gymName,
    equipment: fields.equipment.default([]),
    note: fields.note.optional(),
    weights: fields.weights.optional(),
  })
  .meta({ id: 'NewGym' });

export const gymChangeBody = z
  .object({
    name: gymName.optional(),
    equipment: fields.equipment.optional(),
    note: fields.note.optional(),
    weights: fields.weights.optional(),
  })
  .meta({ id: 'GymChange' });

const weightKind = z.enum(['dumbbells', 'kettlebells', 'plates', 'stack', 'bands']);

export const equipmentCatalogue = z
  .object({
    categories: z.array(
      z.object({
        id: z.string(),
        name: z.string(),
        items: z.array(
          z.object({
            id: z.string(),
            name: z.string(),
            weights: weightKind.nullable().describe('Which part of `GymWeights` it is loaded with'),
            words: z.array(z.string()).describe('Other words to find it by, in lower case'),
          }),
        ),
      }),
    ),
    presets: z
      .array(
        z.object({
          id: z.string(),
          name: z.string(),
          hint: z.string(),
          equipment: z.array(z.string()),
        }),
      )
      .describe('Ready-made lists to start a gym from'),
    travel: z
      .array(z.object({ id: z.string(), name: z.string() }))
      .describe('Ready-made gyms to train at for one day, for `PUT /v1/gyms/active`'),
    usual_weights: z
      .object({
        dumbbells: z.array(z.number()),
        kettlebells: z.array(z.number()),
        stack: z.object({ min: z.number(), max: z.number(), step: z.number() }),
      })
      .describe('What a gym that does not say is taken to have, in kilograms'),
  })
  .meta({ id: 'EquipmentCatalogue' });

export const gymNowResource = z
  .object({
    gym: z
      .object({
        id: z.string(),
        name: z.string(),
        items: z.array(z.string()),
        weights: gymWeights.nullable(),
      })
      .nullable()
      .describe('The gym trained at now; null when none is chosen and every exercise is offered'),
    usual_gym_id: z.string().nullable(),
    only_today: z.boolean().describe('Chosen for today only; tomorrow it is the usual gym again'),
    travel: z.string().nullable().describe('Which ready-made gym it is, on a day away'),
  })
  .meta({ id: 'GymNow' });

export const gymChoiceBody = z
  .union([
    z.object({
      gym_id: rowId.nullable().describe('Null for no gym: every exercise is offered'),
      only_today: z
        .boolean()
        .default(false)
        .describe('For today only; null or the usual gym then ends a choice made for today'),
    }),
    z.object({ travel: z.enum(Object.keys(TRAVEL_NAMES) as [string, ...string[]]) }),
  ])
  .meta({ id: 'GymChoice' });

export const outOfReachResource = z
  .object({
    exercises: z.array(
      z
        .object({
          exercise_id: z.string(),
          equipment: z.array(z.string()).describe('What the gym lacks for it'),
        })
        .meta({ id: 'ExerciseOutOfReach' }),
    ),
  })
  .meta({ id: 'ExercisesOutOfReach' });
