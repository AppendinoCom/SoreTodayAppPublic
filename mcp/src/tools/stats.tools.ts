import { z } from 'zod';
import { tool } from './tool.js';

const VIEWS = {
  training: 'stats/training',
  progress: 'stats/progress',
  muscles: 'stats/muscles',
  recovery: 'stats/recovery',
  exercises: 'stats/exercises',
  records: 'stats/records',
  record_events: 'stats/record-events',
  cardio: 'stats/cardio',
  body_weight: 'body-weights/trend',
  body_measurements: 'body-measurements/trend',
} as const;

/** The views that are about now or about the whole log, not about a period. */
const TIMELESS = new Set(['recovery', 'records']);

export const trainingStats = tool({
  name: 'training_stats',
  title: 'Training statistics',
  description:
    'The numbers of the Progress tab, by `view`. progress: whether the lifter moves toward their goal, key lifts and what stands out (start here); training: workouts, time, sets, volume, records and how much of the plan was done; muscles: sets, recovery and progress per muscle against the recommended range; recovery: how fresh legs, push and pull are now; exercises: every exercise with its best set and change; records: bests of every exercise; record_events: records that fell in the period; cardio; body_weight and body_measurements: the trend. A period is compared with the one before.',
  access: 'read',
  input: z.object({
    view: z.enum(Object.keys(VIEWS) as [keyof typeof VIEWS, ...(keyof typeof VIEWS)[]]),
    weeks: z
      .number()
      .int()
      .min(1)
      .max(520)
      .default(8)
      .describe('Whole weeks up to this one; recovery and records do not take it'),
  }),
  async run({ api }, { view, weeks }) {
    const query = TIMELESS.has(view) ? {} : { weeks };
    return api.get<Record<string, unknown>>(`v1/${VIEWS[view]}`, query);
  },
});

export const statsTools = [trainingStats];
