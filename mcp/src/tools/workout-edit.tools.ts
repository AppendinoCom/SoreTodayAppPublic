import { z } from 'zod';
import { workoutSummary, type ApiWorkout } from '../compact.js';
import { tool } from './tool.js';

const id = z.string().min(1).max(200);
const instant = z.iso.datetime({ offset: true });
const path = (workoutId: string) => `v1/workouts/${encodeURIComponent(workoutId)}`;

export const changeWorkout = tool({
  name: 'change_workout',
  title: 'Rename or move a workout',
  description:
    'Changes the name, the start or the length of a workout. A finished one keeps its length when it is moved, and its sets move along.',
  access: 'write',
  input: z.object({
    workout_id: id,
    name: z.string().trim().min(1).max(500).nullable().optional(),
    started_at: instant.optional(),
    duration_seconds: z.number().int().min(60).optional().describe('Without pauses'),
  }),
  async run({ api }, { workout_id, ...change }) {
    return workoutSummary(await api.send<ApiWorkout>('PATCH', path(workout_id), change));
  },
});

export const deleteWorkout = tool({
  name: 'delete_workout',
  title: 'Delete a workout',
  description:
    'Deletes a workout with every set logged in it, for good; its records are counted again without it. Ask the lifter first and name the workout.',
  access: 'delete',
  input: z.object({ workout_id: id }),
  async run({ api }, { workout_id }) {
    await api.send('DELETE', path(workout_id));
    return { deleted: workout_id };
  },
});

// prettier-ignore
const ACTIVITIES = [
  'run', 'treadmill', 'rowing', 'bike', 'air-bike', 'elliptical', 'stairs', 'ski-erg',
  'jump-rope', 'walk', 'swim', 'cycle', 'hike', 'other',
] as const;

export const logCardio = tool({
  name: 'log_cardio',
  title: 'Log a cardio session',
  description:
    'Logs a run, ride, swim or other cardio already done, as a finished workout. For one still going on use start_workout and log_set.',
  access: 'write',
  input: z.object({
    activity: z.enum(ACTIVITIES),
    name: z.string().trim().min(1).max(200).optional().describe('What "other" was'),
    started_at: instant,
    seconds: z.number().int().min(1),
    meters: z.number().positive().optional(),
    details: z
      .object({
        hr: z.number().int().optional().describe('Average heart rate'),
        hrMax: z.number().int().optional(),
        effort: z.number().int().min(1).max(10).optional().describe('How hard it felt'),
        kcal: z.number().optional(),
        elev: z.number().optional().describe('Metres climbed'),
        incline: z.number().optional().describe('Percent'),
        level: z.number().optional().describe('Of the machine'),
      })
      .optional(),
  }),
  async run({ api }, session) {
    return api.send<Record<string, unknown>>('POST', 'v1/cardio/log', session);
  },
});

interface ApiNotes {
  notes: { id: string; text: string; created_at: string }[];
}
const notesOf = ({ notes }: ApiNotes) => ({
  notes: notes.map(({ id: noteId, text, created_at }) => ({ id: noteId, text, created_at })),
});
const notesPath = (exerciseId: string) => `v1/exercises/${encodeURIComponent(exerciseId)}/notes`;

export const listExerciseNotes = tool({
  name: 'list_exercise_notes',
  title: 'List notes on an exercise',
  description:
    'The lifter’s own notes on an exercise (cues, seat height); the first is shown in a workout.',
  access: 'read',
  input: z.object({ exercise_id: id }),
  async run({ api }, { exercise_id }) {
    return notesOf(await api.get<ApiNotes>(notesPath(exercise_id)));
  },
});

export const writeExerciseNote = tool({
  name: 'write_exercise_note',
  title: 'Write a note on an exercise',
  description: 'Adds a note on an exercise, before the others, or changes one with note_id.',
  access: 'write',
  input: z.object({
    exercise_id: id,
    text: z.string().trim().min(1).max(5000),
    note_id: id.optional(),
  }),
  async run({ api }, { exercise_id, text, note_id }) {
    const path = notesPath(exercise_id);
    return notesOf(
      note_id === undefined
        ? await api.send<ApiNotes>('POST', path, { text })
        : await api.send<ApiNotes>('PATCH', `${path}/${encodeURIComponent(note_id)}`, { text }),
    );
  },
});

export const workoutEditTools = [
  changeWorkout,
  deleteWorkout,
  logCardio,
  listExerciseNotes,
  writeExerciseNote,
];
