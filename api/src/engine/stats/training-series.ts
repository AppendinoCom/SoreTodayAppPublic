import { type LifterCalendar } from '../calendar/lifter-calendar.js';
import { countsAsActivity, dayOfWorkout, sumBy, type LogWorkout } from './log.js';
import { bucketsOf, inBuckets, isWithin, type Bucket, type DaySpan } from './period.js';
import type { ProgramWeek } from './program-weeks.js';
import { medianOf } from './strength-trend.js';
import { workoutTotals } from './workout-totals.js';

/** Training over time: what each week or month held and when the lifter trains. */

/** A workout boiled down for the figures. */
export interface WorkoutFacts {
  id: string;
  day: string;
  /** The lifter's hour it was started in, 0 to 23. */
  hour: number;
  /** 1 Monday to 7 Sunday. */
  weekday: number;
  /** Null when unknown (no end, or a span that says nothing). */
  seconds: number | null;
  sets: number;
  volume: number;
  /** Records it set, one per exercise and kind. */
  records: number;
}

/** Sessions the plan asked for and what became of them. */
export interface Adherence {
  planned: number;
  done: number;
  skipped: number;
}

export interface TrainingTotals extends Adherence {
  workouts: number;
  trainingDays: number;
  seconds: number;
  /** The usual length: the middle one of the workouts with a known length; null without any. */
  medianSeconds: number | null;
  sets: number;
  volume: number;
  records: number;
}

export interface TrainingBucket extends DaySpan, TrainingTotals {}

export function workoutFacts(
  workouts: readonly LogWorkout[],
  recordsOf: ReadonlyMap<string, number>,
  calendar: LifterCalendar,
): WorkoutFacts[] {
  return workouts.filter(countsAsActivity).map((workout) => {
    const local = new Date(Date.parse(workout.startedAt) + calendar.utcOffsetMinutes * 60_000);
    const totals = workoutTotals(workout.startedAt, workout.completedAt, workout.exercises, {
      pausedSeconds: workout.pausedSeconds,
      pausedAt: workout.pausedAt,
    });
    return {
      id: workout.id,
      day: dayOfWorkout(workout, calendar),
      hour: local.getUTCHours(),
      weekday: local.getUTCDay() || 7,
      seconds: totals.durationSeconds,
      sets: totals.workSets,
      volume: totals.volume,
      records: recordsOf.get(workout.id) ?? 0,
    };
  });
}

/** A planned item of the weekly plan with whether it was done. */
export interface PlannedDay {
  day: string;
  isDone: boolean;
}

/** What the plan asked for: the days of the programs trained and the sessions of the weekly plan. */
export interface PlanFacts {
  programWeeks: readonly ProgramWeek[];
  sessions: readonly PlannedDay[];
}

function adherenceOf(weeks: readonly ProgramWeek[], sessions: readonly PlannedDay[]): Adherence {
  return {
    planned: sumBy(weeks, (week) => week.planned) + sessions.length,
    done: sumBy(weeks, (week) => week.done) + sessions.filter((session) => session.isDone).length,
    skipped: sumBy(weeks, (week) => week.skipped),
  };
}

function totalsOf(facts: readonly WorkoutFacts[], adherence: Adherence): TrainingTotals {
  const lengths = facts.flatMap(({ seconds }) => (seconds === null ? [] : [seconds]));
  return {
    workouts: facts.length,
    trainingDays: new Set(facts.map((workout) => workout.day)).size,
    seconds: sumBy(lengths, (seconds) => seconds),
    medianSeconds: lengths.length === 0 ? null : Math.round(medianOf(lengths)),
    sets: sumBy(facts, (workout) => workout.sets),
    volume: Math.round(sumBy(facts, (workout) => workout.volume)),
    records: sumBy(facts, (workout) => workout.records),
    ...adherence,
  };
}

/** Everything done in a span of days. */
export function trainingTotals(
  facts: readonly WorkoutFacts[],
  plan: PlanFacts,
  span: DaySpan,
): TrainingTotals {
  return totalsOf(
    facts.filter((workout) => isWithin(workout.day, span)),
    adherenceOf(
      plan.programWeeks.filter((week) => isWithin(week.startedOn, span)),
      plan.sessions.filter((session) => isWithin(session.day, span)),
    ),
  );
}

/** The same per week or month of the span, empty ones included. */
export function trainingSeries(
  facts: readonly WorkoutFacts[],
  plan: PlanFacts,
  span: DaySpan,
  by: Bucket,
  calendar: LifterCalendar,
): TrainingBucket[] {
  const buckets = bucketsOf(span, by, calendar);
  const workouts = inBuckets(facts, (workout) => workout.day, buckets);
  const weeks = inBuckets(plan.programWeeks, (week) => week.startedOn, buckets);
  const sessions = inBuckets(plan.sessions, (session) => session.day, buckets);
  return buckets.map((bucket, i) => ({
    ...bucket,
    ...totalsOf(workouts[i] ?? [], adherenceOf(weeks[i] ?? [], sessions[i] ?? [])),
  }));
}

export interface TimeShare {
  workouts: number;
  sets: number;
  seconds: number;
}

/** When the lifter trains: by weekday (from the week's first day) and by hour of the day. */
export function trainingTimes(
  facts: readonly WorkoutFacts[],
  span: DaySpan,
  calendar: LifterCalendar,
): { weekdays: (TimeShare & { weekday: number })[]; hours: (TimeShare & { hour: number })[] } {
  const own = facts.filter((workout) => isWithin(workout.day, span));
  const shareOf = (some: readonly WorkoutFacts[]): TimeShare => ({
    workouts: some.length,
    sets: sumBy(some, (workout) => workout.sets),
    seconds: sumBy(some, (workout) => workout.seconds ?? 0),
  });
  return {
    weekdays: Array.from({ length: 7 }, (_, i) => ((calendar.firstWeekday - 1 + i) % 7) + 1).map(
      (weekday) => ({
        weekday,
        ...shareOf(own.filter((workout) => workout.weekday === weekday)),
      }),
    ),
    hours: Array.from({ length: 24 }, (_, hour) => ({
      hour,
      ...shareOf(own.filter((workout) => workout.hour === hour)),
    })),
  };
}
