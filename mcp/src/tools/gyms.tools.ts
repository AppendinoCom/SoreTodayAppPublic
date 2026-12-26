import { z } from 'zod';
import type { ApiClient } from '../api-client.js';
import { withoutEmpty } from '../compact.js';
import { tool } from './tool.js';

const id = z.string().min(1).max(200);

interface ApiGym {
  id: string;
  name: string;
  items: string[];
  note: string | null;
  weights: Record<string, unknown> | null;
}
interface ApiActiveGym {
  gym: { id: string; name: string } | null;
  usual_gym_id: string | null;
  only_today: boolean;
  travel: string | null;
}
interface ApiEquipment {
  categories: { id: string; name: string; items: { id: string; name: string }[] }[];
  presets: { id: string; name: string; hint: string; equipment: string[] }[];
}

const gymOf = ({ id, name, items, note, weights }: ApiGym) =>
  withoutEmpty({ id, name, equipment: items, note, weights });

const activeOf = ({ gym, usual_gym_id, only_today, travel }: ApiActiveGym) => ({
  trains_at: gym === null ? null : { id: gym.id, name: gym.name },
  ...withoutEmpty({ only_today: only_today || null, usual_gym_id, travel }),
});

export const listGyms = tool({
  name: 'list_gyms',
  title: 'List gyms',
  description:
    'The lifter’s gyms with their equipment and weights (kilograms), and the one trained at now: suggested workouts, swaps and the weight to load go by it. trains_at null: no gym, every exercise is offered.',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    const [{ gyms }, active] = await Promise.all([
      api.get<{ gyms: ApiGym[] }>('v1/gyms'),
      api.get<ApiActiveGym>('v1/gyms/active'),
    ]);
    return { ...activeOf(active), gyms: gyms.map(gymOf) };
  },
});

export const chooseGym = tool({
  name: 'choose_gym',
  title: 'Say where the lifter trains',
  description:
    'Sets the gym trained at: from now on, or only_today. On a day away give travel instead: a hotel gym, bodyweight only or outdoors, for today. gym_id null: no gym.',
  access: 'write',
  input: z.object({
    gym_id: id.nullable().optional(),
    only_today: z.boolean().optional(),
    travel: z.enum(['hotel', 'bodyweight', 'outdoors']).optional(),
  }),
  async run({ api }, { gym_id, only_today, travel }) {
    if (travel === undefined && gym_id === undefined)
      throw new Error('Give gym_id (null for no gym) or travel');
    const choice = travel === undefined ? { gym_id, only_today } : { travel };
    return activeOf(await api.send<ApiActiveGym>('PUT', 'v1/gyms/active', choice));
  },
});

/**
 * Refuses ids that are no equipment. The API keeps them for a newer app; from an assistant they are
 * a slip, and the gym would go without the machine and nobody would know.
 */
async function assertKnownEquipment(api: ApiClient, chosen: readonly string[]): Promise<void> {
  const { categories } = await api.get<ApiEquipment>('v1/gyms/equipment');
  const known = new Set(categories.flatMap(({ items }) => items.map((item) => item.id)));
  const unknown = chosen.filter((each) => !known.has(each));
  if (unknown.length > 0)
    throw new Error(
      `Nothing was saved. Not in list_gym_equipment: ${unknown.join(', ')}. Take the closest id there, or leave it out and tell the lifter.`,
    );
}

export const saveGym = tool({
  name: 'save_gym',
  title: 'Add or change a gym',
  description:
    'Adds a gym, or with gym_id changes one: only the fields given, equipment as the whole list, so add to what list_gyms gave. Take the ids from list_gym_equipment; others are refused.',
  access: 'write',
  input: z.object({
    gym_id: id.optional().describe('Left out: a new gym'),
    name: z.string().trim().min(1).max(500).optional().describe('Needed for a new gym'),
    equipment: z.array(z.string().min(1).max(200)).max(500).optional(),
    note: z.string().max(20_000).nullable().optional(),
    weights: z
      .looseObject({
        dumbbells: z.array(z.number().positive()).max(200).optional(),
        kettlebells: z.array(z.number().positive()).max(200).optional(),
      })
      .nullable()
      .optional()
      .describe(
        'Weights the gym has in kilograms, replaced as a whole: pass back what list_gyms gave with the change; null when it does not say',
      ),
  }),
  async run({ api }, { gym_id, ...gym }) {
    if (gym_id === undefined && gym.name === undefined) throw new Error('A new gym needs a name');
    if (gym.equipment !== undefined) await assertKnownEquipment(api, gym.equipment);
    const saved =
      gym_id === undefined
        ? await api.send<ApiGym>('POST', 'v1/gyms', gym)
        : await api.send<ApiGym>('PATCH', `v1/gyms/${encodeURIComponent(gym_id)}`, gym);
    return gymOf(saved);
  },
});

export const listGymEquipment = tool({
  name: 'list_gym_equipment',
  title: 'List what a gym can have',
  description:
    'Ids of the equipment for save_gym, by category, and ready-made lists (commercial gym, home…) to start from.',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    const { categories, presets } = await api.get<ApiEquipment>('v1/gyms/equipment');
    return {
      equipment: Object.fromEntries(
        categories.map(({ name, items }) => [
          name,
          Object.fromEntries(items.map((item) => [item.id, item.name])),
        ]),
      ),
      ready_made: presets,
    };
  },
});

export const gymTools = [listGyms, chooseGym, saveGym, listGymEquipment];
