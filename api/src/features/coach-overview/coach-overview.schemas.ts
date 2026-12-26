import { z } from 'zod';
import { ITEM_STATUSES } from '../../engine/week-planner/progress.js';
import { calendarDay } from '../../model/primitives.js';
import { dayNoteResource, plannedSessionResource } from '../../model/resources.js';

const clientResource = z
  .object({
    user_id: z.uuid(),
    member_id: z.string(),
    display_name: z.string().nullable(),
    relationship_id: z.uuid(),
    since: z.string().describe('When the coaching link became active'),
  })
  .meta({ id: 'CoachedClient' });

const lastWorkout = z
  .object({
    id: z.string(),
    title: z.string().describe("The workout's name, or its program day"),
    started_at: z.string(),
    completed_at: z.string().nullable(),
    records: z.number().int().min(0),
  })
  .meta({ id: 'CoachOverviewWorkout' });

const clientWeek = z
  .object({
    start: calendarDay.describe('Monday of the week, UTC'),
    done: z.number().int().min(0).describe('Finished workouts started this week'),
    planned: z
      .number()
      .int()
      .min(0)
      .describe('Strength and cardio sessions planned this week; rest days are not counted'),
    records: z
      .number()
      .int()
      .min(0)
      .describe("Records set this week, one per exercise and kind, by the app's record rules"),
  })
  .meta({ id: 'CoachClientWeek' });

const clientProgram = z
  .object({
    id: z.string(),
    name: z.string(),
    cycle: z.number().int(),
    week: z.number().int().describe('The week the client is in, from 1'),
    weeks: z.number().int().nullable().describe('Weeks in the program; null without weeks'),
    paused: z.boolean(),
    starts_on: calendarDay
      .nullable()
      .describe('The day the run begins when that is still to come; null once begun'),
    ends_soon: z.boolean().describe('The client is in the last or second-to-last week'),
  })
  .meta({ id: 'CoachClientProgram' });

export const clientSummaryResource = z
  .object({
    client: clientResource,
    last_workout: lastWorkout.nullable(),
    week: clientWeek,
    program: clientProgram.nullable(),
  })
  .meta({ id: 'CoachClientSummary' });

const feedEvent = z
  .object({
    kind: z
      .enum(['workout_finished', 'planned_missed', 'day_skipped'])
      .describe('day_skipped: the client skipped a day of their program run (title is its name)'),
    at: z.string(),
    client: clientResource,
    title: z.string().nullable(),
    program_name: z.string().nullable(),
    week_number: z.number().int().nullable(),
    workout_id: z.string().nullable(),
    records: z.number().int().nullable(),
    planned_id: z.string().nullable(),
    day: calendarDay.nullable(),
  })
  .meta({ id: 'CoachFeedEvent' });

export const coachOverviewResource = z
  .object({
    today: calendarDay,
    week_start: calendarDay,
    clients: z.array(clientSummaryResource),
    feed: z
      .array(feedEvent)
      .describe(
        'Finished workouts, planned sessions that passed undone and skipped program days, last 14 days, newest first',
      ),
  })
  .meta({ id: 'CoachOverview' });

const calendarSession = plannedSessionResource
  .safeExtend({
    status: z
      .enum(ITEM_STATUSES)
      .describe(
        'missed: its day passed and nothing was trained; the feed and the notifications go by the same rule',
      ),
  })
  .meta({ id: 'CoachPlannedSession' });

export const clientCalendarResource = z
  .object({
    from: calendarDay,
    to: calendarDay,
    workouts: z.array(
      z.object({
        id: z.string(),
        title: z.string(),
        day: calendarDay,
        started_at: z.string(),
        finished: z.boolean(),
      }),
    ),
    planned: z.array(calendarSession),
    notes: z.array(dayNoteResource),
  })
  .meta({ id: 'CoachClientCalendar' });
