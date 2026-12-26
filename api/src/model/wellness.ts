import { z } from 'zod';
import { READINESS_CHOICES, READINESS_LEVELS } from '../engine/wellness/readiness-plan.js';
import { calendarDay, instant } from './primitives.js';
import { snapshotDetails } from './wellness-snapshot.js';

/**
 * Wellness days and check-ins (docs/WELLNESS.md 1.7, 6.3). Health data: never logged. The documents
 * are the app's own JSON (camelCase, every field optional): the server checks the type of the
 * fields it names and keeps every other key as it comes, so a newer app can add a signal without
 * a deployment. No score is computed here; `scores` is the snapshot the writing device computed.
 */

const moment = z.iso.datetime({ offset: true });
const minutes = z
  .number()
  .int()
  .min(0)
  .max(24 * 60);
const measure = z.number().nullish();
const answer = z.number().int().min(1).max(5);

/** The main sleep of the night that ended on the day. */
export const nightSleepDocument = z
  .looseObject({
    start: moment.optional().describe('First sample of the session, in-bed time included'),
    end: moment.optional(),
    asleepFrom: moment.optional().describe('First asleep moment: the night window starts'),
    asleepTo: moment.optional(),
    asleepMinutes: minutes.optional(),
    inBedMinutes: minutes.optional(),
    awakeMinutes: minutes.optional(),
    awakenings: z.number().int().min(0).optional(),
    hasStages: z.boolean().optional().describe('False when the source wrote only "asleep"'),
    deepMinutes: minutes.optional(),
    remMinutes: minutes.optional(),
    lightMinutes: minutes.optional(),
    source: z.string().max(500).optional().describe('The app or device that recorded the night'),
  })
  .meta({ id: 'WellnessNight' });

/** The scores the writing device computed for the day; the API answers from them. */
export const wellnessScores = z
  .looseObject({
    algorithm: z
      .number()
      .int()
      .min(1)
      .describe('Version of the formulas; the app rewrites its snapshots when it goes up'),
    sleep: z.number().int().min(0).max(100).nullish().describe('Sleep score, 0-100'),
    sleepNeeded: minutes.nullish().describe('Minutes of sleep the night needed'),
    readiness: z.number().int().min(1).max(100).nullish().describe('Readiness score, 1-100'),
    readinessBand: z.string().max(40).nullish().describe('low, moderate or high'),
    bodySignalsOff: z
      .boolean()
      .nullish()
      .describe('Several body signals were outside their normal range'),
    checkInAt: moment
      .nullish()
      .describe('The check-in these numbers count, by its answeredAt; absent when they count none'),
    at: moment.nullish().describe('When the phone last changed these numbers'),
    ...snapshotDetails,
  })
  .meta({ id: 'WellnessScores' });

/** What the health store said about one day, and the device's score snapshot. */
export const wellnessDayDocument = z
  .looseObject({
    sleep: nightSleepDocument.nullish(),
    naps: minutes.nullish().describe('Minutes napped'),
    hrv: measure.describe('Mean heart rate variability in the night window, ms'),
    hrvKind: z.string().max(40).nullish().describe('sdnn or rmssd'),
    nightHr: measure.describe('Mean heart rate in the night window, bpm'),
    restingKind: z.string().max(40).nullish().describe("night, or store: the store's resting HR"),
    dayHr: measure.describe('Mean heart rate of the waking day before, bpm'),
    respiratoryRate: measure.describe('Breaths a minute in the night window'),
    spo2: measure.describe('Blood oxygen in the night window, %'),
    temperature: measure.describe('Night temperature: degrees, or a deviation (temperatureKind)'),
    temperatureKind: z.string().max(40).nullish().describe('celsius or deviation'),
    steps: z.number().int().min(0).nullish(),
    activeEnergy: z.number().min(0).nullish().describe('kcal'),
    vo2max: measure,
    scores: wellnessScores.nullish(),
  })
  .meta({ id: 'WellnessDayDocument' });

/** The lifter's morning check-in. */
export const checkInDocument = z
  .looseObject({
    soreness: answer.describe('1 (none) to 5 (very sore)'),
    rested: answer.describe('How rested: 1 (drained) to 5 (fresh)'),
    stress: answer.describe('1 (calm) to 5 (very stressed)'),
    answeredAt: moment.describe('When it was last saved'),
    bedtime: z
      .string()
      .regex(/^\d{2}:\d{2}$/)
      .optional()
      .describe('A night logged by hand: bedtime on the wall clock'),
    wakeTime: z
      .string()
      .regex(/^\d{2}:\d{2}$/)
      .optional(),
    sleepQuality: answer.optional().describe('1 (poor) to 5 (great), with the two times'),
    restingHr: z.number().int().min(0).max(300).optional().describe('Typed by the lifter, bpm'),
    hrv: z.number().min(0).max(1000).optional().describe('Typed by the lifter, ms'),
  })
  .meta({ id: 'CheckInDocument' });

const wallClock = z
  .string()
  .regex(/^([01]\d|2[0-3]):[0-5]\d$/)
  .describe('On the wall clock, `23:05`');

/** What the lifter answers in the check-in; when it was answered is the server's to say. */
export const checkInAnswers = z
  .object({
    soreness: answer.describe('1 (none) to 5 (very sore)'),
    rested: answer.describe('How rested: 1 (drained) to 5 (fresh)'),
    stress: answer.describe('1 (calm) to 5 (very stressed)'),
    bedtime: wallClock.optional().describe('For a night no watch recorded, with the wake time'),
    wakeTime: wallClock.optional(),
    sleepQuality: answer.optional().describe('1 (poor) to 5 (great), with the two times'),
    restingHr: z.number().int().optional().describe('30 to 130 bpm'),
    hrv: z.number().optional().describe('5 to 250 ms'),
  })
  .meta({ id: 'CheckInAnswers' });

/** One day of wellness; the row's `id` is the day. */
export const wellnessDayData = z
  .object({ day: calendarDay, document: wellnessDayDocument })
  .meta({ id: 'WellnessDayData' });

/** One morning check-in; the row's `id` is the day. */
export const wellnessCheckInData = z
  .object({ day: calendarDay, document: checkInDocument })
  .meta({ id: 'WellnessCheckInData' });

/** Collections whose row id is the calendar day in `data.day`: one row a day. */
export const DAY_KEYED = ['wellness_days', 'wellness_check_ins'] as const;

/**
 * What the lifter answered to the day's Readiness offer (docs/wellness/READINESS_PLAN.md §11.8),
 * read from the app's `readinessPlan.<day>` setting. The morning's band and score are not repeated:
 * they are in the day's `scores`.
 */
export const wellnessPlan = z
  .object({
    choice: z
      .enum(READINESS_CHOICES)
      .describe(
        'What the lifter chose for the day: hold (same weights as last time), lighter (fewer sets and more reps in reserve; on a cardio-only day, easier cardio), asPlanned (trained as planned), move (moved the day), rest (rested)',
      ),
    level: z
      .enum(READINESS_LEVELS)
      .describe(
        'What Readiness offered: hold (keep weights), lighter (a lighter session) or asPlanned (no change offered)',
      ),
    auto: z
      .boolean()
      .describe(
        'True when the app applied the offer on its own (a setting) instead of the lifter picking it',
      ),
  })
  .meta({ id: 'WellnessPlan' });

/** One day as the read API answers it: signals, the device's score snapshot and the check-in. */
export const wellnessDayResource = z
  .object({
    day: calendarDay,
    values: wellnessDayDocument
      .omit({ scores: true })
      .describe('What the health store said: the night and the signals; empty without them'),
    scores: wellnessScores
      .nullable()
      .describe('The snapshot the writing device computed; null without one'),
    check_in: checkInDocument.nullable().describe("The lifter's morning check-in; null without"),
    plan: wellnessPlan
      .optional()
      .describe("The answer to the day's Readiness offer; absent when the lifter gave none"),
    updated_at: instant.describe("The latest write of the day's rows"),
  })
  .meta({ id: 'WellnessDay' });

export type WellnessDayResource = z.output<typeof wellnessDayResource>;
