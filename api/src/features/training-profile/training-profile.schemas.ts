import { z } from 'zod';
import { instant } from '../../model/primitives.js';

/** The setting the app keeps the training profile under (`TrainingProfile.settingsKey`). */
export const TRAINING_PROFILE_KEY = 'trainingProfile';

/** The app's names, as it stores them; other values read as not set. */
export const trainingGoal = z
  .enum(['loseFat', 'generalFitness', 'buildMuscle', 'getStronger'])
  .describe('What the lifter trains for; it decides reps, rest, sets and the Progress layout');
export const experienceLevel = z.enum(['beginner', 'intermediate', 'advanced']);
export const splitPreference = z
  .enum(['auto', 'fullBody', 'upperLower', 'pushPullLegs'])
  .describe('auto: chosen from the days per week');
export const exerciseVariety = z.enum(['low', 'medium', 'high']);
export const daysPerWeek = z.number().int().min(1).max(7);
export const sessionMinutes = z.number().int().min(10).max(240);

const fields = {
  goal: trainingGoal,
  level: experienceLevel,
  days_per_week: daysPerWeek,
  session_minutes: sessionMinutes,
  split: splitPreference,
  prescribe_rir: z.boolean().describe('Whether workouts the app builds ask for RIR'),
  variety: exerciseVariety,
};

export type ProfileField = keyof typeof fields;

/** API field -> key in the stored setting. */
export const STORED_KEY: Record<ProfileField, string> = {
  goal: 'goal',
  level: 'level',
  days_per_week: 'daysPerWeek',
  session_minutes: 'sessionMinutes',
  split: 'split',
  prescribe_rir: 'prescribeRir',
  variety: 'variety',
};

export const PROFILE_FIELDS = Object.keys(fields) as ProfileField[];

export const FIELD_SCHEMA: Record<ProfileField, z.ZodType> = fields;

export const trainingProfile = z
  .object({
    goal: trainingGoal.nullable(),
    level: experienceLevel.nullable(),
    days_per_week: daysPerWeek.nullable(),
    session_minutes: sessionMinutes.nullable(),
    split: splitPreference.nullable(),
    prescribe_rir: z.boolean().nullable(),
    variety: exerciseVariety.nullable(),
    updated_at: instant.nullable().describe('Null: the lifter has never set a profile'),
  })
  .describe('null means not set; the app then uses its default (the goal stays unpicked)')
  .meta({ id: 'TrainingProfile' });

export const trainingProfileChange = z
  .object({
    goal: trainingGoal.nullable().optional(),
    level: experienceLevel.nullable().optional(),
    days_per_week: daysPerWeek.nullable().optional(),
    session_minutes: sessionMinutes.nullable().optional(),
    split: splitPreference.nullable().optional(),
    prescribe_rir: z.boolean().nullable().optional(),
    variety: exerciseVariety.nullable().optional(),
  })
  .strict()
  .describe('Only the fields sent change; null clears a field (an unpicked goal)')
  .meta({ id: 'TrainingProfileChange' });

export type TrainingProfileView = z.output<typeof trainingProfile>;
export type TrainingProfileChange = z.output<typeof trainingProfileChange>;
