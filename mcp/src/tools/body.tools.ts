import { z } from 'zod';
import { tool } from './tool.js';

interface WeighIn {
  id: string;
  day: string;
  kilograms: number;
}

export const logBodyWeight = tool({
  name: 'log_body_weight',
  title: 'Log body weight',
  description: 'Logs a weigh-in in kilograms. A second one on the same day replaces the first.',
  access: 'write',
  input: z.object({
    kilograms: z.number().gt(0).lt(1000),
    day: z.iso.date().optional().describe('YYYY-MM-DD; today by default'),
  }),
  async run({ api, today }, { kilograms, day }) {
    const weighIn = await api.send<WeighIn>('POST', 'v1/body-weights', {
      kilograms,
      day: day ?? today(),
    });
    return { id: weighIn.id, day: weighIn.day, kilograms: weighIn.kilograms };
  },
});

export const listBodyWeights = tool({
  name: 'list_body_weights',
  title: 'List body weights',
  description: 'Weigh-ins in kilograms, latest first.',
  access: 'read',
  input: z.object({
    from: z.iso.date().optional(),
    to: z.iso.date().optional(),
    limit: z.number().int().min(1).max(365).default(30),
  }),
  async run({ api }, query) {
    const { weigh_ins } = await api.get<{ weigh_ins: WeighIn[] }>('v1/body-weights', query);
    return { weigh_ins: weigh_ins.map(({ id, day, kilograms }) => ({ id, day, kilograms })) };
  },
});

interface Measurement {
  id: string;
  day: string;
  kind: string;
  value: number;
}

export const listBodyMeasurements = tool({
  name: 'list_body_measurements',
  title: 'List body measurements',
  description:
    'Body measurements (waist, chest, biceps_left, body_fat, ...), latest day first. Lengths are in centimetres, body_fat in percent.',
  access: 'read',
  input: z.object({
    from: z.iso.date().optional(),
    to: z.iso.date().optional(),
    kind: z
      .string()
      .regex(/^[a-z][a-z0-9_]{0,39}$/)
      .optional()
      .describe('Only this kind, e.g. waist or body_fat'),
    limit: z.number().int().min(1).max(365).default(60),
  }),
  async run({ api }, query) {
    const { measurements } = await api.get<{ measurements: Measurement[] }>(
      'v1/body-measurements',
      query,
    );
    return {
      measurements: measurements.map(({ id, day, kind, value }) => ({
        id,
        day,
        kind,
        value,
        unit: kind === 'body_fat' ? 'percent' : 'cm',
      })),
    };
  },
});

const sides = ['biceps', 'forearm', 'thigh', 'calf'].flatMap((part) => [
  `${part}_left`,
  `${part}_right`,
]);

export const logBodyMeasurement = tool({
  name: 'log_body_measurement',
  title: 'Log a body measurement',
  description:
    'Logs a measurement: a length in centimetres, body_fat in percent. A second one of the kind on the same day replaces the first.',
  access: 'write',
  input: z.object({
    kind: z.enum(['body_fat', 'neck', 'shoulders', 'chest', 'waist', 'hips', ...sides]),
    value: z.number().positive().max(1000),
    day: z.iso.date().optional().describe('YYYY-MM-DD; today by default'),
  }),
  async run({ api, today }, { day, ...body }) {
    const made = await api.send<Measurement>('POST', 'v1/body-measurements', {
      ...body,
      day: day ?? today(),
    });
    return { id: made.id, day: made.day, kind: made.kind, value: made.value };
  },
});

export const bodyTools = [logBodyWeight, listBodyWeights, logBodyMeasurement, listBodyMeasurements];
