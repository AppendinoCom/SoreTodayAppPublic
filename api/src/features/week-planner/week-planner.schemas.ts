import { z } from 'zod';
import { plannedSessionDocument } from '../../model/documents.js';
import { calendarDay } from '../../model/primitives.js';
import { plannedSessionKind } from '../../model/rows.js';
import { weekKinds } from '../../engine/plan/week-kind.js';
import { TRAINING_GOALS } from '../../engine/cardio/prefs.js';
import { BANDS } from '../../engine/week-planner/forecast.js';
import { PROPOSAL_KINDS } from '../../engine/week-planner/proposals.js';
import { ITEM_STATUSES } from '../../engine/week-planner/progress.js';

const minutes = z.number().int().min(0);

const weekPlanItem = z
  .object({
    id: z.string().describe('Of a proposed item only good until the proposal is accepted'),
    day: calendarDay,
    kind: plannedSessionKind,
    sort_order: z.number().int(),
    document: plannedSessionDocument,
    status: z.enum(ITEM_STATUSES),
    is_own: z.boolean().describe('The lifter put it there: the planner never changes it'),
    is_proposed: z.boolean().describe('Offered by the planner and not kept yet'),
    added_minutes: minutes.describe(
      'Minutes this cardio took over from sessions that were missed, skipped or cut short; `document.minutes` has them already',
    ),
    can_move: z.boolean().describe('Whether it may go to another day of the week'),
  })
  .meta({ id: 'WeekPlanItem' });

const band = z.enum(BANDS);

const weekPlanDay = z
  .object({
    day: calendarDay,
    items: z.array(weekPlanItem),
    program_day: z
      .object({
        program_id: z.string(),
        week_number: z.number().int(),
        day_id: z.string(),
        name: z.string(),
      })
      .nullable()
      .describe(
        'The day of the followed program that falls here while its days are not planned: the one up next is today’s until something is trained; null once the week has lifting or rest of the planner, kept or proposed',
      ),
    did: z
      .object({ lifting: z.boolean(), work_sets: z.number().int(), cardio_minutes: minutes })
      .nullable()
      .describe('What was trained on the day; null when nothing was'),
    forecast: z
      .object({ legs: band, upper: band })
      .nullable()
      .describe('How fresh the body will be that morning; only for the days after today'),
  })
  .meta({ id: 'WeekPlanDay' });

const weekPlanTotals = z
  .object({
    lifting_days_done: z.number().int(),
    lifting_days: z
      .number()
      .int()
      .describe(
        'Days of lifting, done or planned; for a followed program whose days are not planned, the days of the program’s week, and `lifting_days_done` those of them done',
      ),
    program_week: z
      .number()
      .int()
      .nullable()
      .describe(
        'The week of the followed program those days are of; null where they are of the calendar week',
      ),
    work_sets: z.number().int().describe('Working sets of lifting done'),
    cardio_minutes_done: minutes,
    cardio_minutes_ahead: minutes.describe('Minutes of the cardio still to come in the week'),
    cardio_minutes_left: minutes.describe('Minutes of the target neither done nor planned'),
    cardio_minutes_target: minutes.nullable().describe('Null when the lifter plans no cardio'),
    zone2_minutes_planned: minutes.describe('Minutes of the planned cardio meant for zone 2'),
    zone_minutes_done: z
      .array(minutes)
      .nullable()
      .describe('Minutes done in heart-rate zones 1 to 5; null when no watch recorded them'),
  })
  .meta({ id: 'WeekPlanTotals' });

const weekPlanProposal = z
  .object({
    day: calendarDay.describe('The program day it is about'),
    title: z.string(),
    kind: z
      .enum(PROPOSAL_KINDS)
      .describe(
        'swap: trained on another day; milder: a set fewer on each lift of the part; taper: fewer sets of every lift before a race',
      ),
    part: z.enum(['legs', 'upper']).describe('What the activity needs fresh'),
    with: z
      .object({
        day: calendarDay,
        title: z.string().nullable().describe('The program day that comes from there, if any'),
      })
      .nullable()
      .describe('For a swap: where the day goes'),
    fewer_sets_percent: z.number().int().nullable().describe('For a taper'),
    activity: weekPlanItem
      .pick({ id: true, day: true, kind: true, sort_order: true, document: true })
      .describe('What it makes room for; it may be next week'),
  })
  .meta({ id: 'WeekPlanProposal' });

const missedSession = weekPlanItem
  .pick({ kind: true, document: true })
  .describe('A session of the plan, a program day by its name, or a routine of the week')
  .meta({ id: 'MissedSession' });

export const weekPlan = z
  .object({
    week_start: calendarDay,
    today: calendarDay,
    is_current: z.boolean().describe('Whether it is this week: the only one the planner plans'),
    is_managed: z.boolean().describe('A coach plans the week: it is only read'),
    is_accepted: z.boolean().describe('Whether the lifter keeps a plan of the planner'),
    setup: z.object({
      is_done: z.boolean().describe('Whether the lifter set the planner up (`weekPlanner`)'),
      has_profile: z.boolean(),
      goal: z.enum(TRAINING_GOALS),
      days_per_week: z.number().int(),
      min_rest_days: z.number().int(),
    }),
    lifting_from: z
      .enum(['program', 'routines', 'smart'])
      .describe(
        'Where the lifting comes from: the program followed, the week of routines, a split',
      ),
    week_kind: z.enum(weekKinds),
    days: z.array(weekPlanDay),
    totals: weekPlanTotals,
    missed_yesterday: z
      .array(missedSession)
      .describe(
        'What yesterday left undone, for the first look at today: empty once something was trained today, and in any week but this one',
      ),
    proposals: z
      .array(weekPlanProposal)
      .describe(
        'What an activity that matters asks of the program days near it, not answered yet, the earliest day first; `POST /v1/week-plan/proposals` answers',
      ),
  })
  .meta({ id: 'WeekPlan' });

const today = calendarDay
  .optional()
  .describe("The lifter's day; by default the one of the calendar their phone synced");

export const weekPlanQuery = z.object({
  day: calendarDay.optional().describe('A day of the week to show; this week when left out'),
  today,
});

export const acceptBody = z.object({ today }).meta({ id: 'WeekPlanAccept' });

const itemId = z.string().min(1).max(200);

export const changeBody = z
  .object({
    today,
    change: z.discriminatedUnion('type', [
      z.object({ type: z.literal('move'), id: itemId, to: calendarDay }),
      z.object({ type: z.literal('swap'), day: calendarDay, with: calendarDay }),
      z.object({ type: z.literal('remove'), id: itemId }),
      z.object({ type: z.literal('rest_days') }),
    ]),
  })
  .describe(
    'move and remove an item, swap what two days hold, or set the rest days right after an item changed elsewhere. Changing a proposal accepts it, except for an item of the lifter’s own.',
  )
  .meta({ id: 'WeekPlanChange' });

export const answerBody = z
  .object({
    today,
    activity_id: itemId,
    day: calendarDay.describe('The program day of the proposal'),
    answer: z
      .enum(['accept', 'decline', 'undo'])
      .describe(
        'accept moves the day for this week, or makes its workout lighter once it is started; decline never offers it again; undo takes either back',
      ),
  })
  .meta({ id: 'WeekPlanProposalAnswer' });

export type ProposalAnswer = z.output<typeof answerBody>;
export type WeekPlanView = z.output<typeof weekPlan>;
export type WeekChange = z.output<typeof changeBody>['change'];
