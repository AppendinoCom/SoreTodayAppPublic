import { dayBeginsAt, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { daysBetween } from '../stats/period.js';
import { muscleRecovery, type MuscleRecovery } from '../stats/recovery.js';
import { forecastAt, type ForecastLog } from '../week-planner/forecast.js';
import { focusOf, type Focus, type PlanItem } from '../week-planner/item.js';
import {
  AHEAD_DAYS,
  aheadOf,
  beforeRace,
  NOTHING_AHEAD,
  spentToday,
  withToday,
  type AheadAdjustment,
} from './ahead.js';
import type { DayAdvice } from './day-advice.js';
import type { TodayTraining } from './today.js';

/** The hour a workout of a later day is made for. */
const MORNING_HOUR = 8;
const HOUR = 3_600_000;
/** The moment a session of a later day is made for. */
export const morningOf = (day: string, calendar: LifterCalendar): Date =>
  new Date(Date.parse(dayBeginsAt(day, calendar)) + MORNING_HOUR * HOUR);

export interface SmartDayInput extends ForecastLog {
  now: Date;
  today: string;
  training: TodayTraining;
  advice: DayAdvice;
  /** The plan's items of today, and those after it as far as a race is looked for. */
  todays: readonly PlanItem[];
  upcoming: readonly PlanItem[];
  /** After lifting today, a second session today. */
  againToday: boolean;
  /** A workout as if nothing were planned ahead. */
  planAsUsual: boolean;
}

/** The day a Smart workout is made for and what it is made from (the app's `smart_day.dart`). */
export interface SmartDay {
  day: string;
  isToday: boolean;
  /** The moment it is made for: now, or the morning of the day. */
  moment: Date;
  recovery: MuscleRecovery[];
  /** The plans of the days after it. */
  plans: PlanItem[];
  ahead: AheadAdjustment;
  againToday: boolean;
  /** What the plan's lifting on that day asks for, when the lifter chose nothing. */
  focus: Focus | null;
}

function aheadFor(input: SmartDayInput, day: string, plans: readonly PlanItem[]): AheadAdjustment {
  if (input.planAsUsual) return NOTHING_AHEAD;
  const ahead = aheadOf(plans, day);
  const isToday = day === input.today;
  const withDone = isToday ? withToday(ahead, input.training.cardio) : ahead;
  return beforeRace(withDone, input.upcoming, day);
}

export function smartDay(input: SmartDayInput): SmartDay {
  const { now, today, training, advice, upcoming, calendar } = input;
  const isLater = advice.continueId === null && advice.day > today;
  const day = isLater && !input.againToday ? advice.day : today;
  const isToday = day === today;
  const moment = isToday ? now : morningOf(day, calendar);
  const plans = upcoming.filter((item) => {
    const away = daysBetween(day, item.day);
    return away >= 1 && away <= AHEAD_DAYS;
  });
  const real = isToday
    ? muscleRecovery(input.workouts, input.infoOf, now)
    : forecastAt(moment, [...input.todays, ...upcoming], input, { now, today });
  const isAgain = input.againToday && isLater;
  const didLift = training.liftedIds.length > 0;
  return {
    ...{ day, isToday, moment, plans, againToday: isAgain },
    recovery: isAgain && didLift ? spentToday(real, training.trainedMuscles) : real,
    ahead: aheadFor(input, day, plans),
    focus: isToday || advice.planned === null ? null : focusOf(advice.planned),
  };
}
