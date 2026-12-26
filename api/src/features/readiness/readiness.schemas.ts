import { z } from 'zod';
import { OFFER_KINDS, READINESS_CONFIDENCES } from '../../engine/wellness/readiness-offer.js';
import { READINESS_CHOICES } from '../../engine/wellness/readiness-plan.js';
import { slotDocument } from '../../model/documents.js';
import { calendarDay } from '../../model/primitives.js';

const choice = z.enum(READINESS_CHOICES);

const today = calendarDay
  .optional()
  .describe("The lifter's day; by default today on their calendar. At most a day off the server's");

const session = z
  .object({
    name: z
      .string()
      .nullable()
      .describe('The program day or the routine; null for an item without a name of its own'),
    item_id: z.string().nullable().describe('Its item of the weekly plan, when it is one'),
  })
  .nullable();

/** What the day's Readiness asks of the plan (docs/wellness/READINESS_PLAN.md 11.3). */
export const readinessToday = z
  .object({
    day: calendarDay,
    offer: z
      .object({
        kind: z
          .enum(OFFER_KINDS)
          .describe(
            'hold: keep last time’s weights; lighter: a lighter session; restFirst: rest, or a lighter session; cardio: easier cardio, with no lifting left today',
          ),
        confidence: z
          .enum(READINESS_CONFIDENCES)
          .describe('How sure the score is: checkInOnly, learning (the normal is) or full'),
        choices: z.array(choice).describe('What can be answered, the main one first'),
      })
      .nullable()
      .describe('Null when nothing is asked: answered, a workout begun, or nothing to suggest'),
    answer: z
      .object({
        choice,
        auto: z.boolean().describe('Applied on its own, not picked'),
        cardio_only: z.boolean().describe('About the cardio of the day alone'),
      })
      .nullable()
      .describe('What was answered; null once a stronger level asks again'),
    can_change: z.boolean().describe('Whether taking the answer back brings the offer back'),
    has_started: z.boolean().describe('A workout of today was started: the answer stays'),
    lifting: session.describe('The first lifting still to do today'),
    cardio: session.describe('The first cardio still to do today'),
  })
  .meta({ id: 'ReadinessToday' });
export type ReadinessToday = z.output<typeof readinessToday>;

export const todayQuery = z.object({
  today,
  smart: z
    .stringbool()
    .optional()
    .describe('Before a Smart workout: the lifting offer, even with no lifting planned'),
});

export const easedBody = z
  .object({ slots: z.array(slotDocument).min(1).max(100) })
  .meta({ id: 'EasedPlanRequest' });

export const easedPlan = z
  .object({
    slots: z
      .array(slotDocument)
      .nullable()
      .describe('The same exercises with the sets they get; null when they stay as planned'),
  })
  .meta({ id: 'EasedPlan' });

export const answerBody = z.object({
  choice: choice
    .nullable()
    .describe('One of the choices of the offer; null takes the answer back, and the move it made'),
  today,
  smart: z.boolean().optional(),
});
