import { z } from 'zod';
import { tool } from './tool.js';

const goal = z
  .enum(['loseFat', 'generalFitness', 'buildMuscle', 'getStronger'])
  .describe('What the lifter trains for; it shapes generated workouts and the Progress tab');

export const getTrainingProfile = tool({
  name: 'get_training_profile',
  title: 'Get the training profile',
  description:
    'The training goal, experience level, days a week, session minutes, split, whether workouts ask for RIR, and exercise variety; null means not set (an unpicked goal). weight_unit is the unit the lifter reads weights in, though every tool takes and gives kilograms.',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    const [profile, { settings }] = await Promise.all([
      api.get<Record<string, unknown>>('v1/training-profile'),
      api.get<{ settings: { key: string; value: unknown }[] }>('v1/settings'),
    ]);
    const unit = settings.find(({ key }) => key === 'weightUnit')?.value;
    return { ...profile, weight_unit: unit ?? 'kg' };
  },
});

export const updateTrainingProfile = tool({
  name: 'update_training_profile',
  title: 'Update the training profile',
  description:
    'Changes only the fields given, for example the goal. null clears a field. Ask the lifter before changing their goal.',
  access: 'write',
  input: z.object({
    goal: goal.nullable().optional(),
    level: z.enum(['beginner', 'intermediate', 'advanced']).nullable().optional(),
    days_per_week: z.number().int().min(1).max(7).nullable().optional(),
    session_minutes: z.number().int().min(10).max(240).nullable().optional(),
    split: z
      .enum(['auto', 'fullBody', 'upperLower', 'pushPullLegs'])
      .nullable()
      .optional()
      .describe('auto: chosen from the days per week'),
    prescribe_rir: z.boolean().nullable().optional(),
    variety: z.enum(['low', 'medium', 'high']).nullable().optional(),
  }),
  async run({ api }, change) {
    return api.send<Record<string, unknown>>('PATCH', 'v1/training-profile', change);
  },
});

export const getAccountCapabilities = tool({
  name: 'get_account_capabilities',
  title: 'Get what the account may do',
  description:
    'What this account may use on this server: sync (data on the server), api (API keys, MCP), coach (managing clients), publish. Each with granted, its source and until. Read it instead of guessing why a tool was refused.',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    return api.get<Record<string, unknown>>('v1/account/capabilities');
  },
});

export const profileTools = [getTrainingProfile, updateTrainingProfile, getAccountCapabilities];
