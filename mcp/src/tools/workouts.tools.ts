import { z } from 'zod';
import {
  compactSet,
  workoutDetail,
  workoutSummary,
  type ApiSet,
  type ApiWorkout,
} from '../compact.js';
import { tool } from './tool.js';

const id = z.string().min(1).max(200);
const instant = z.iso.datetime({ offset: true });

const setFields = {
  weight: z.number().nullable().optional().describe('In kilograms; 1 kg is 2.20462 lb'),
  weight_text: z.string().max(200).nullable().optional().describe('A load in words: "red band"'),
  reps: z.number().int().min(0).nullable().optional(),
  rir: z
    .number()
    .min(0)
    .max(10)
    .nullable()
    .optional()
    .describe('Reps in reserve. Only when the lifter gives one; never on a warm-up'),
  seconds: z.number().int().min(0).nullable().optional().describe('For holds and cardio'),
  meters: z.number().min(0).nullable().optional().describe('Distance, for cardio'),
};

export const listWorkouts = tool({
  name: 'list_workouts',
  title: 'List workouts',
  description: 'Workouts, latest first, one line each. Page with `before` = `next`.',
  access: 'read',
  input: z.object({
    limit: z.number().int().min(1).max(50).default(10),
    before: z.string().max(400).optional().describe('`next` from the previous page'),
  }),
  async run({ api }, { limit, before }) {
    const page = await api.get<{ workouts: ApiWorkout[]; next: string | null }>('v1/workouts', {
      limit,
      before,
    });
    return { workouts: page.workouts.map(workoutSummary), next: page.next };
  },
});

export const getWorkout = tool({
  name: 'get_workout',
  title: 'Get a workout',
  description:
    'One workout with its exercises and every logged set. summary: true adds what it came to: totals, records, sets per muscle and the same workout the time before.',
  access: 'read',
  input: z.object({ workout_id: id, summary: z.boolean().optional() }),
  async run({ api }, { workout_id, summary }) {
    const path = `v1/workouts/${encodeURIComponent(workout_id)}`;
    const detail = workoutDetail(await api.get<ApiWorkout>(path));
    if (summary !== true) return detail;
    return { ...detail, summary: await api.get<Record<string, unknown>>(`${path}/summary`) };
  },
});

export const startWorkout = tool({
  name: 'start_workout',
  title: 'Start a workout',
  description:
    'Starts a workout now: free and empty, from a routine (its slots become the plan), or the day the active program is up to (`program_day: true`, see plan_today). A workout done earlier and not logged: give `started_at` and `completed_at` and it is logged finished in one step; add its sets with log_set.',
  access: 'write',
  input: z.object({
    routine_id: id.optional(),
    program_day: z.boolean().optional(),
    name: z.string().min(1).max(500).optional(),
    started_at: instant.optional(),
    completed_at: instant.optional(),
  }),
  async run({ api }, input) {
    return workoutDetail(await api.send<ApiWorkout>('POST', 'v1/workouts', input));
  },
});

export const finishWorkout = tool({
  name: 'finish_workout',
  title: 'Finish a workout',
  description: 'Marks a workout done, now or at `completed_at`.',
  access: 'write',
  input: z.object({ workout_id: id, completed_at: instant.optional() }),
  async run({ api }, { workout_id, completed_at }) {
    const workout = await api.send<ApiWorkout>(
      'POST',
      `v1/workouts/${encodeURIComponent(workout_id)}/finish`,
      completed_at === undefined ? {} : { completed_at },
    );
    return workoutSummary(workout);
  },
});

const pauseStep = (step: 'pause' | 'resume', title: string, description: string) =>
  tool({
    name: `${step}_workout`,
    title,
    description,
    access: 'write',
    input: z.object({ workout_id: id }),
    async run({ api }, { workout_id }) {
      const workout = await api.send<ApiWorkout>(
        'POST',
        `v1/workouts/${encodeURIComponent(workout_id)}/${step}`,
        {},
      );
      return workoutSummary(workout);
    },
  });

export const pauseWorkout = pauseStep(
  'pause',
  'Pause a workout',
  "Pauses a workout in progress: its clock and the rest timer stop and the pause is left out of the workout's time (`duration_seconds`) until resume_workout. A paused or finished workout stays as it is.",
);

export const resumeWorkout = pauseStep(
  'resume',
  'Resume a workout',
  'Resumes a paused workout; the pause is added to the time left out. finish_workout also ends a pause going on.',
);

export const noteWorkout = tool({
  name: 'note_workout',
  title: 'Note on a workout',
  description:
    "Keeps the lifter's note on a whole workout (how it went, what to change next time), replacing the one it had. An empty note takes it off. Write only what the lifter said.",
  access: 'write',
  input: z.object({ workout_id: id, note: z.string().max(5000) }),
  async run({ api }, { workout_id, note }) {
    const workout = await api.send<ApiWorkout>(
      'PATCH',
      `v1/workouts/${encodeURIComponent(workout_id)}`,
      { note },
    );
    return workoutDetail(workout);
  },
});

export const logSet = tool({
  name: 'log_set',
  title: 'Log a set',
  description:
    'Logs a set in a workout. The exercise joins the workout with its first set; the set goes after the others of its type. Use exercise ids from search_exercises (library ones start with `lib.`).',
  access: 'write',
  input: z.object({
    workout_id: id,
    exercise_id: id,
    slot_id: id
      .optional()
      .describe(
        'The slot of the plan the set is for; left out, the slot of the exercise with nothing logged yet',
      ),
    type: z.string().max(40).default('working').describe('working, warmup, drop, failure, …'),
    ...setFields,
  }),
  async run({ api }, { workout_id, ...set }) {
    const logged = await api.send<ApiSet>(
      'POST',
      `v1/workouts/${encodeURIComponent(workout_id)}/sets`,
      set,
    );
    return compactSet(logged);
  },
});

export const changeSet = tool({
  name: 'change_set',
  title: 'Change a set',
  description: 'Changes a logged set. Fields left out stay as they are; null clears one.',
  access: 'write',
  input: z.object({ set_id: id, type: z.string().max(40).optional(), ...setFields }),
  async run({ api }, { set_id, ...change }) {
    return compactSet(
      await api.send<ApiSet>('PATCH', `v1/sets/${encodeURIComponent(set_id)}`, change),
    );
  },
});

export const removeSet = tool({
  name: 'remove_set',
  title: 'Remove a set',
  description: 'Removes a logged set; later sets of its type move up one place.',
  access: 'delete',
  input: z.object({ set_id: id }),
  async run({ api }, { set_id }) {
    await api.send('DELETE', `v1/sets/${encodeURIComponent(set_id)}`);
    return { removed: set_id };
  },
});

export const workoutTools = [
  listWorkouts,
  getWorkout,
  startWorkout,
  logSet,
  changeSet,
  removeSet,
  finishWorkout,
  pauseWorkout,
  resumeWorkout,
  noteWorkout,
];
