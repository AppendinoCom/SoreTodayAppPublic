import { z } from 'zod';
import { MODALITY_IDS } from '../../engine/cardio/modality.js';
import { SUGGESTION_REASONS } from '../../engine/cardio/suggestion.js';
import { SESSION_TYPES } from '../../engine/cardio/template.js';
import { CARDIO_REASONS } from '../../engine/generator/cardio-advice.js';
import { guidePart } from '../../model/cardio-guide.js';
import { cardioSegmentDocument } from '../../model/documents.js';
import { calendarDay } from '../../model/primitives.js';
import { doneToday, plannedRef } from './smart-workout.schemas.js';

const activity = z.enum(MODALITY_IDS).describe('A way to do cardio, by its catalogue id');

export const cardioTodayQuery = z.object({
  today: calendarDay.optional().describe("The lifter's day; today in UTC when left out"),
  activity: activity.optional().describe('Picked by hand: the session is laid out for it'),
});
export type CardioTodayWish = z.output<typeof cardioTodayQuery>;

const suggested = z
  .object({
    day: calendarDay,
    type: z.enum(SESSION_TYPES),
    activity,
    reason: z.enum(SUGGESTION_REASONS),
    is_optional: z.boolean().describe('The week’s cardio is done: this one is extra'),
    paces: z
      .enum(['own', 'beginner'])
      .nullable()
      .describe('Where its paces come from: the lifter’s results or a beginner’s; null by effort'),
    minutes: z.number().int().describe('About how long it takes'),
    run_walk: z.boolean().describe('Its hard parts are runs between walks'),
    parts: z.array(guidePart).describe('Every part in order, as it is led'),
    segments: z
      .array(cardioSegmentDocument)
      .describe('The same as a plan stores it: `cardio.segments` of POST /v1/workouts'),
  })
  .meta({ id: 'SuggestedCardio' });

export const cardioToday = z
  .object({
    today: calendarDay,
    advice: z
      .object({
        day: calendarDay.describe('The day cardio is next suggested for'),
        reason: z.enum(CARDIO_REASONS),
        workout_id: z.string().nullable().describe('The cardio workout in progress'),
        planned: plannedRef.nullable().describe('The plan’s cardio on a later day'),
        easy_only: z.boolean().describe('More cardio today is easy only'),
        for_readiness: z.boolean().describe('Only because of the day’s Readiness answer'),
        done_today: z.array(doneToday),
      })
      .meta({ id: 'CardioAdvice' }),
    suggestion: suggested
      .nullable()
      .describe('For today while cardio is still needed; null once today is covered'),
    more_today: suggested.nullable().describe('What more today would be, once today is covered'),
    next: suggested.nullable().describe('The session of `advice.day`, once today is covered'),
    activities: z
      .array(
        z.object({
          activity,
          group: z
            .enum(['at_gym', 'no_equipment', 'elsewhere', 'skipped'])
            .describe('Whether the gym has what it is done on, or the lifter does not do it'),
          can_suggest: z.boolean().describe('`activity` of this request takes it'),
        }),
      )
      .describe('Every activity in the order to offer them: the last ones done lead their group'),
  })
  .meta({ id: 'CardioToday' });
export type CardioTodayJson = z.output<typeof cardioToday>;
export type SuggestedCardioJson = z.output<typeof suggested>;
