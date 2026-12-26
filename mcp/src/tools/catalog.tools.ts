import { z } from 'zod';
import {
  catalogPlanDetail,
  catalogPlanSummary,
  type ApiCatalogPlan,
  type ApiCatalogPlanDetail,
} from '../compact-plan.js';
import { withoutEmpty } from '../compact.js';
import { tool } from './tool.js';

const path = 'v1/catalog/plans';
const planId = z.string().min(1).max(200).describe('Plan id from find_ready_plans');
const several = (values: readonly unknown[] | undefined) =>
  values === undefined || values.length === 0 ? undefined : values.join(',');

export const findReadyPlans = tool({
  name: 'find_ready_plans',
  title: 'Find ready-made plans',
  description:
    'Ready-made programs, specializations and routine folders the lifter can add, by name, kind, training days, level or who they are for. `owned` marks those the lifter already has. Look at one with get_ready_plan before you recommend it.',
  access: 'read',
  input: z.object({
    query: z.string().max(200).optional().describe('Words of the name'),
    types: z
      .array(z.enum(['program', 'specialization', 'routines']))
      .optional()
      .describe('program (weeks), specialization (one muscle group or lift), routines (a folder)'),
    days_per_week: z.array(z.number().int().min(1).max(7)).optional().describe('Any of these'),
    levels: z.array(z.enum(['beginner', 'intermediate', 'advanced'])).optional(),
    audience: z.enum(['women', 'men']).optional().describe('Also finds plans for everyone'),
    limit: z.number().int().min(1).max(100).default(20),
  }),
  async run({ api }, { query, types, days_per_week, levels, audience, limit }) {
    const { plans } = await api.get<{ plans: ApiCatalogPlan[] }>(path, {
      ...{ q: query, type: several(types), days: several(days_per_week) },
      ...{ level: several(levels), audience },
    });
    return {
      plans: plans.slice(0, limit).map(catalogPlanSummary),
      ...(plans.length > limit && { more: plans.length - limit }),
    };
  },
});

export const getReadyPlan = tool({
  name: 'get_ready_plan',
  title: 'Look at a ready-made plan',
  description:
    'What a ready-made plan is and the days of one of its weeks, each exercise with its sets. `75%` is of the one-rep max; the weights it means are told once the lifter has the plan (get_program, plan_today).',
  access: 'read',
  input: z.object({
    plan_id: planId,
    week: z
      .number()
      .int()
      .min(1)
      .optional()
      .describe('A week from week_list. Left out: week 1 with what the plan is and how it works'),
  }),
  async run({ api }, { plan_id, week }) {
    const url = `${path}/${encodeURIComponent(plan_id)}`;
    const plan = await api.get<ApiCatalogPlanDetail>(url, { week });
    return catalogPlanDetail(plan, week === undefined);
  },
});

interface ApiPlanAdded extends Record<string, unknown> {
  outcome: string;
}

export const addReadyPlan = tool({
  name: 'add_ready_plan',
  title: 'Add a ready-made plan',
  description:
    'Makes a ready-made plan the lifter’s own. A program is added once (`already_owned` changes nothing) and starts when they follow no program (`started`); a folder is added as a new copy each time, so ask first when it is `owned`. With `day_id` only that routine of a folder is added.',
  access: 'write',
  input: z.object({
    plan_id: planId,
    day_id: z.string().min(1).max(200).optional().describe('A day of a folder (get_ready_plan)'),
  }),
  async run({ api }, { plan_id, day_id }) {
    const body = day_id === undefined ? {} : { routine: day_id };
    return withoutEmpty(
      await api.send<ApiPlanAdded>('POST', `${path}/${encodeURIComponent(plan_id)}/add`, body),
    );
  },
});

export const catalogTools = [findReadyPlans, getReadyPlan, addReadyPlan];
