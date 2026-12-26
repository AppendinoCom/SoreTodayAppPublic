import { z } from 'zod';
import { tool } from './tool.js';
import { wellnessDay, type ApiWellnessDay } from './wellness.tools.js';

const fiveStep = z.number().int().min(1).max(5);
const clock = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/);

export const answerCheckIn = tool({
  name: 'answer_check_in',
  title: 'Answer the morning check-in',
  description:
    'Saves the check-in of a day, every answer replaced: soreness 1 none to 5 very sore, rested 1 drained to 5 fresh, stress 1 calm to 5 very stressed. Only what the lifter told you; the scores count it once their phone works them out again.',
  access: 'write',
  input: z.object({
    day: z.iso.date().optional().describe('YYYY-MM-DD; today by default'),
    soreness: fiveStep,
    rested: fiveStep,
    stress: fiveStep,
    bedtime: clock.optional().describe('For a night no watch recorded, "23:05", with wake_time'),
    wake_time: clock.optional(),
    sleep_quality: fiveStep.optional().describe('1 poor to 5 great, with the two times'),
    resting_hr: z.number().int().min(30).max(130).optional(),
    hrv: z.number().min(5).max(250).optional(),
  }),
  async run({ api, today }, { day, wake_time, sleep_quality, resting_hr, ...answers }) {
    const saved = await api.send<ApiWellnessDay>('PUT', `v1/wellness/check-ins/${day ?? today()}`, {
      ...answers,
      ...{ wakeTime: wake_time, sleepQuality: sleep_quality, restingHr: resting_hr },
    });
    return wellnessDay(saved);
  },
});

export const getReadiness = tool({
  name: 'get_readiness',
  title: 'What today’s Readiness asks',
  description:
    'What the app suggests for today’s training after the night and the check-in: offer (hold keep last time’s weights, lighter, restFirst, cardio) with the choices, or the answer already given. offer null: train as planned.',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    return api.get<Record<string, unknown>>('v1/wellness/readiness');
  },
});

export const answerReadiness = tool({
  name: 'answer_readiness',
  title: 'Answer today’s Readiness',
  description:
    'Answers the offer of get_readiness with one of its choices; the first workout of the day then starts that way. move puts the session on tomorrow. null takes the answer back.',
  access: 'write',
  input: z.object({
    choice: z.enum(['hold', 'lighter', 'asPlanned', 'move', 'rest']).nullable(),
  }),
  async run({ api }, body) {
    return api.send<Record<string, unknown>>('PUT', 'v1/wellness/readiness/answer', body);
  },
});

export const readinessTools = [answerCheckIn, getReadiness, answerReadiness];
