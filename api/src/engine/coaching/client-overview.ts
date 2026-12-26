import { localDay, UTC_CALENDAR, type LifterCalendar } from '../calendar/lifter-calendar.js';
import type { ItemStatus } from '../week-planner/progress.js';

/**
 * What a coach's overview says about one client (docs/adr/0005-coach-features.md). Pure: the
 * service hands in the client's rows. Days are the client's calendar days (UTC when the app sent no calendar).
 */

export interface OverviewWorkout {
  id: string;
  title: string;
  startedAt: string;
  completedAt: string | null;
  /** Records the workout set (`records.ts`): one per exercise and kind. */
  records: number;
}

export interface OverviewPlanned {
  id: string;
  day: string;
  kind: 'strength' | 'cardio' | 'rest';
  title: string | null;
  workoutId: string | null;
  done: boolean;
  /** The client left it out on purpose. */
  skipped: boolean;
}

export interface OverviewRun {
  programId: string;
  programName: string;
  cycle: number;
  /** The week the client is in, from 1. */
  week: number;
  /** Weeks in the program; null for a program without weeks. */
  weeks: number | null;
  paused: boolean;
  /** The client's day the run begins when that is still to come; null once begun. */
  startsOn: string | null;
  /** Days of the cycle the client skipped lately, for the feed. */
  skipped: { at: string; weekNumber: number; dayId: string; dayName: string | null }[];
}

export interface ClientWeek {
  start: string;
  /** Finished workouts started this week. */
  done: number;
  /** Planned strength and cardio sessions this week; rest days are not counted. */
  planned: number;
  records: number;
}

export interface ClientProgram {
  id: string;
  name: string;
  cycle: number;
  week: number;
  weeks: number | null;
  paused: boolean;
  /** The day the run begins when that is still to come. */
  startsOn: string | null;
  /** The client is in the last or the second-to-last week of the program. */
  endsSoon: boolean;
}

export type ClientEvent =
  | { kind: 'workout_finished'; at: string; workoutId: string; title: string; records: number }
  | { kind: 'planned_missed'; at: string; plannedId: string; day: string; title: string | null }
  | {
      kind: 'day_skipped';
      at: string;
      programName: string;
      weekNumber: number;
      dayId: string;
      title: string | null;
    };

export interface ClientOverviewInput {
  today: string;
  weekStart: string;
  /** The first day the feed looks at. */
  feedFrom: string;
  workouts: readonly OverviewWorkout[];
  planned: readonly OverviewPlanned[];
  run: OverviewRun | null;
  /** The client's calendar, for the day of each workout; UTC when left out. */
  calendar?: LifterCalendar;
}

export interface ClientOverview {
  lastWorkout: OverviewWorkout | null;
  week: ClientWeek;
  program: ClientProgram | null;
  events: ClientEvent[];
}

const dayOf = (instant: string, calendar: LifterCalendar | undefined): string =>
  localDay(instant, calendar ?? UTC_CALENDAR);

/** The day the client is on, and the days with a finished workout. */
export interface ClientDays {
  today: string;
  trainedDays: ReadonlySet<string>;
}

/**
 * How a planned session of the client stands: the one rule for the feed, the notifications and
 * the calendar. It counts as done when it was started, marked done, or trained that day.
 */
export function plannedStatus(
  item: OverviewPlanned,
  { today, trainedDays }: ClientDays,
): ItemStatus {
  if (item.workoutId !== null) return 'done';
  if (item.skipped) return 'skipped';
  if (item.done || trainedDays.has(item.day)) return 'done';
  if (item.day < today) return item.kind === 'rest' ? 'done' : 'missed';
  return item.day === today ? 'today' : 'upcoming';
}

export function programOf(run: OverviewRun | null): ClientProgram | null {
  if (run === null) return null;
  const left = run.weeks === null ? null : run.weeks - run.week;
  return {
    id: run.programId,
    name: run.programName,
    cycle: run.cycle,
    week: run.week,
    weeks: run.weeks,
    paused: run.paused,
    startsOn: run.startsOn,
    endsSoon: run.startsOn === null && left !== null && left <= 1,
  };
}

function eventsOf(input: ClientOverviewInput, trainedDays: ReadonlySet<string>): ClientEvent[] {
  const finished: ClientEvent[] = input.workouts
    .filter((w) => w.completedAt !== null && dayOf(w.startedAt, input.calendar) >= input.feedFrom)
    .map((w) => ({
      kind: 'workout_finished',
      at: w.completedAt ?? w.startedAt,
      workoutId: w.id,
      title: w.title,
      records: w.records,
    }));
  const missed: ClientEvent[] = input.planned
    .filter(
      (item) =>
        item.day >= input.feedFrom &&
        plannedStatus(item, { today: input.today, trainedDays }) === 'missed',
    )
    .map((item) => ({
      kind: 'planned_missed',
      at: `${item.day}T23:59:59.000Z`,
      plannedId: item.id,
      day: item.day,
      title: item.title,
    }));
  const skipped: ClientEvent[] = (input.run?.skipped ?? []).map((day) => ({
    kind: 'day_skipped',
    at: day.at,
    programName: input.run?.programName ?? '',
    weekNumber: day.weekNumber,
    dayId: day.dayId,
    title: day.dayName,
  }));
  return [...finished, ...missed, ...skipped].sort((a, b) => b.at.localeCompare(a.at));
}

export function clientOverview(input: ClientOverviewInput): ClientOverview {
  const finished = input.workouts.filter((w) => w.completedAt !== null);
  const trainedDays = new Set(finished.map((w) => dayOf(w.startedAt, input.calendar)));
  const thisWeek = finished.filter((w) => dayOf(w.startedAt, input.calendar) >= input.weekStart);
  const latest = [...finished].sort((a, b) => b.startedAt.localeCompare(a.startedAt))[0];
  return {
    lastWorkout: latest ?? null,
    week: {
      start: input.weekStart,
      done: thisWeek.length,
      planned: input.planned.filter((item) => item.kind !== 'rest' && item.day >= input.weekStart)
        .length,
      records: thisWeek.reduce((sum, w) => sum + w.records, 0),
    },
    program: programOf(input.run),
    events: eventsOf(input, trainedDays),
  };
}
