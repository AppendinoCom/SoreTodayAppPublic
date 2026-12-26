import { z } from 'zod';
import type { ApiClient } from '../api-client.js';
import { withoutEmpty } from '../compact.js';
import { tool } from './tool.js';

/**
 * The generated workout and the planned week. The same wish on the same day gives the same
 * workout, so taking a suggestion repeats the wish instead of sending the whole plan back.
 */

const wish = z.object({
  minutes: z.number().int().min(1).max(300).optional().describe('The closest offered length'),
  focus: z.enum(['fullBody', 'upper', 'lower', 'push', 'pull', 'legs']).optional(),
  muscles: z
    .array(z.string().min(1).max(200))
    .min(1)
    .max(20)
    .optional()
    .describe('Instead of focus, the most important first, e.g. Chest'),
  gym_id: z
    .string()
    .min(1)
    .max(200)
    .nullable()
    .optional()
    .describe('From list_gyms; where they train now when left out, null for every exercise'),
  another: z.number().int().min(0).max(1000).optional().describe('1, 2, … for a different workout'),
  again_today: z.boolean().optional().describe('A second session on a day already trained'),
});

interface ApiLift {
  exercise_id: string;
  name: string;
  muscle: string;
  work_sets: number;
  warmup_sets: number;
  reps: string | null;
  rir: number | null;
  rest_seconds: number | null;
  load: { kilograms: number } | null;
}
interface ApiSuggestion {
  today: string;
  advice: { reason: string; workout_id: string | null };
  goal: string;
  has_profile: boolean;
  gym: { id: string; name: string } | null;
  minutes: number;
  targets: { muscle: string; percent: number }[];
  workout: {
    plan: Record<string, unknown>;
    title: string;
    lifts: ApiLift[];
    cardio: { name: string; minutes: number; placement: string } | null;
    estimated_minutes: number;
  } | null;
}

function suggest(api: ApiClient, { another, ...rest }: z.output<typeof wish>) {
  return api.send<ApiSuggestion>('POST', 'v1/smart-workout', {
    ...rest,
    ...(another !== undefined && { shuffles: another }),
  });
}

const liftOf = (lift: ApiLift) =>
  withoutEmpty({
    exercise_id: lift.exercise_id,
    name: lift.name,
    muscle: lift.muscle,
    warmup_sets: lift.warmup_sets || null,
    sets: lift.work_sets,
    reps: lift.reps,
    rir: lift.rir,
    rest_seconds: lift.rest_seconds,
    weight: lift.load?.kilograms ?? null,
  });

export const suggestWorkout = tool({
  name: 'suggest_workout',
  title: 'Suggest a workout',
  description:
    'Puts together a workout for today from the gym, the time, the goal, recovery and the plan, as the app does; nothing is saved. Weights are in kilograms. day_state says whether today is already covered. Take it with use_suggested_workout and the same arguments. For a followed program see plan_today first.',
  access: 'read',
  input: wish,
  async run({ api }, args) {
    const { today, advice, goal, has_profile, gym, targets, workout } = await suggest(api, args);
    return withoutEmpty({
      today,
      day_state: advice.reason,
      workout_in_progress: advice.workout_id,
      goal,
      goal_is_default: has_profile ? null : true,
      gym,
      recovered_percent: Object.fromEntries(targets.map((t) => [t.muscle, t.percent])),
      title: workout?.title,
      estimated_minutes: workout?.estimated_minutes,
      exercises: workout?.lifts.map(liftOf),
      cardio: workout?.cardio && {
        name: workout.cardio.name,
        minutes: workout.cardio.minutes,
        placement: workout.cardio.placement,
      },
    });
  },
});

export const useSuggestedWorkout = tool({
  name: 'use_suggested_workout',
  title: 'Take the suggested workout',
  description:
    'Starts the workout suggest_workout showed, or keeps it as a routine. Pass the same arguments as there, or another workout comes out.',
  access: 'write',
  input: wish.extend({ action: z.enum(['start', 'save_as_routine']) }),
  async run({ api }, { action, ...args }) {
    const { workout } = await suggest(api, args);
    if (workout === null) throw new Error('A workout is in progress: finish it first');
    const step = action === 'start' ? 'start' : 'routine';
    return api.send<Record<string, unknown>>('POST', `v1/smart-workout/${step}`, {
      plan: workout.plan,
    });
  },
});

interface ApiWeek {
  week_start: string;
  is_accepted: boolean;
  is_managed: boolean;
  lifting_from: string;
  week_kind: string;
  setup: { is_done: boolean };
  days: { day: string; items: ApiWeekItem[]; did: unknown }[];
  totals: Record<string, unknown>;
}
interface ApiWeekItem {
  id: string;
  kind: string;
  status: string;
  is_own: boolean;
  is_proposed: boolean;
  document: { title?: string; minutes?: number; reason?: string } & Record<string, unknown>;
}

const itemOf = ({ id, kind, status, is_own, is_proposed, document }: ApiWeekItem) =>
  withoutEmpty({
    id,
    kind,
    status,
    title: document.title,
    minutes: document.minutes,
    reason: document.reason,
    strength: document['strength'],
    cardio: document['cardio'],
    activity: document['activity'],
    set_by_lifter: is_own || null,
    proposed: is_proposed || null,
  });

const weekOf = (week: ApiWeek) => ({
  week_start: week.week_start,
  accepted: week.is_accepted,
  managed_by_coach: week.is_managed,
  planner_set_up: week.setup.is_done,
  lifting_from: week.lifting_from,
  week_kind: week.week_kind,
  days: week.days.map(({ day, items, did }) =>
    withoutEmpty({ day, items: items.map(itemOf), done: did }),
  ),
  totals: week.totals,
});

export const suggestWeek = tool({
  name: 'suggest_week',
  title: 'Suggest the rest of the week',
  description:
    'This week with what the app proposes for the days ahead: lifting, cardio and rest by the goal, the days a week and recovery. Items with proposed: true are not in the plan until accept_suggested_week; the lifter’s own items always stay.',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    return weekOf(await api.get<ApiWeek>('v1/week-plan'));
  },
});

export const acceptWeek = tool({
  name: 'accept_suggested_week',
  title: 'Keep the suggested week',
  description:
    'Puts the proposal of suggest_week into the plan, or plans the rest of an accepted week again.',
  access: 'write',
  input: z.object({}),
  async run({ api }) {
    return weekOf(await api.send<ApiWeek>('POST', 'v1/week-plan/accept', {}));
  },
});

export const suggestTools = [suggestWorkout, useSuggestedWorkout, suggestWeek, acceptWeek];
