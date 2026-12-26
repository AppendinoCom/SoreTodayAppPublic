import { z } from 'zod';
import { withoutEmpty } from '../compact.js';
import { exerciseEquipment, muscle } from './exercise-words.js';
import { tool } from './tool.js';

const day = z.iso.date();

interface CatalogEntry {
  id: string;
  name: string;
  primary_muscles: string[];
  secondary_muscles: string[];
  equipment: string[];
  source: string;
}

interface CreatedExercise extends CatalogEntry {
  note: string | null;
  video_url: string | null;
}

export const searchExercises = tool({
  name: 'search_exercises',
  title: 'Search exercises',
  description:
    "Finds exercises among the lifter's own and the bundled library's by name, by the muscle trained first, by equipment, or by several of them at once. Gives the ids the other tools take. For a machine whose name is unknown leave query out and give its equipment id, or equipment machine with the muscle; nothing found by one is no proof, try the other.",
  access: 'read',
  input: z.object({
    query: z.string().trim().min(1).max(100).optional().describe('Words of the name, in any order'),
    muscle: muscle
      .optional()
      .describe('Trained first; Back, Shoulders and Legs stand for every muscle of them'),
    equipment: z
      .string()
      .trim()
      .min(1)
      .max(200)
      .optional()
      .describe(
        'An id from list_gym_equipment (leg-press) or a word exercises list (machine, cable, barbell, bodyweight…)',
      ),
    limit: z.number().int().min(1).max(50).default(10),
  }),
  async run({ api }, { query, muscle, equipment, limit }) {
    if ((query ?? muscle ?? equipment) === undefined)
      throw new Error('Give query, muscle or equipment');
    const found = await api.get<{ exercises: CatalogEntry[] }>('v1/exercises/search', {
      q: query,
      muscle,
      equipment,
      limit,
    });
    return {
      exercises: found.exercises.map((e) =>
        withoutEmpty({
          id: e.id,
          name: e.name,
          primary_muscles: e.primary_muscles,
          secondary_muscles: e.secondary_muscles,
          equipment: e.equipment,
          source: e.source,
        }),
      ),
    };
  },
});

export const exerciseHistory = tool({
  name: 'exercise_history',
  title: 'Exercise history and records',
  description:
    'Records of an exercise (heaviest weight, best estimated 1RM, most reps, best session volume, longest time and distance) and its latest sessions, a cardio session with its distance, time and pace.',
  access: 'read',
  input: z.object({
    exercise_id: z.string().min(1).max(200),
    sessions: z.number().int().min(1).max(50).default(5).describe('How many latest sessions'),
  }),
  async run({ api }, { exercise_id, sessions }) {
    return api.get<Record<string, unknown>>(
      `v1/exercises/${encodeURIComponent(exercise_id)}/history`,
      { limit: sessions },
    );
  },
});

export const weeklyVolume = tool({
  name: 'weekly_volume',
  title: 'Weekly volume per muscle',
  description:
    'Sets per muscle and week (Monday to Sunday), as the app counts them: `sets` is the figure the app shows (a working set 1, a drop, partial, hold, myo-rep or extension 0.5, a secondary muscle half of that); directSets and indirectSets count the work sets of exercises with the muscle as a primary or only a secondary one. Warm-ups and distance sets do not count.',
  access: 'read',
  input: z.object({
    weeks: z.number().int().min(1).max(52).default(4),
    day: day.optional().describe('A day of the last week; today by default'),
  }),
  async run({ api }, { weeks, day: until }) {
    return api.get<Record<string, unknown>>('v1/stats/weekly-volume', { weeks, day: until });
  },
});

export const weeklyCardio = tool({
  name: 'weekly_cardio',
  title: 'Weekly cardio',
  description:
    'Cardio time (seconds) and distance (meters) per week (Monday to Sunday) and exercise, with how many workouts each was done in. Warm-ups do not count.',
  access: 'read',
  input: z.object({
    weeks: z.number().int().min(1).max(52).default(4),
    day: day.optional().describe('A day of the last week; today by default'),
  }),
  async run({ api }, { weeks, day: until }) {
    return api.get<Record<string, unknown>>('v1/stats/weekly-cardio', { weeks, day: until });
  },
});

export const createExercise = tool({
  name: 'create_exercise',
  title: 'Create an exercise',
  description:
    "Adds an exercise of the lifter's own, for one the library does not have. Look with search_exercises first, by name and by muscle with equipment: a second copy of an exercise splits its history. Gives its id for routines and logged sets.",
  access: 'write',
  input: z.object({
    name: z
      .string()
      .trim()
      .min(1)
      .max(500)
      .describe('What it is, then the machine if that matters: Hip Thrust (Booty Builder)'),
    primary_muscles: z.array(muscle).max(10).optional().describe('What it trains, main one first'),
    secondary_muscles: z.array(muscle).max(10).optional().describe('What helps; counts half a set'),
    equipment: z
      .array(exerciseEquipment)
      .max(10)
      .optional()
      .describe('Everything it needs, first what it is known by'),
    input_mode: z
      .enum(['numeric', 'text', 'time', 'distance'])
      .optional()
      .describe(
        'How its sets are logged: weight and reps (numeric, also when left out), a load in words, time, or time and distance',
      ),
    note: z.string().trim().max(5000).optional().describe('Setup or cues, e.g. the seat position'),
    video_url: z
      .url()
      .max(2000)
      .optional()
      .describe('A video the lifter gave; never one made up or guessed'),
  }),
  async run({ api }, input) {
    const created = await api.send<CreatedExercise>('POST', 'v1/exercises', input);
    return withoutEmpty({
      id: created.id,
      name: created.name,
      primary_muscles: created.primary_muscles,
      secondary_muscles: created.secondary_muscles,
      equipment: created.equipment,
      note: created.note,
      video_url: created.video_url,
      source: created.source,
    });
  },
});

export const insightTools = [
  searchExercises,
  exerciseHistory,
  weeklyVolume,
  weeklyCardio,
  createExercise,
];
