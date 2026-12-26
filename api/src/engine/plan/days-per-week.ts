import type { DayRange } from '../catalog/plan-offer.js';
import { isInWeek, programDays, records, weekCount, type JsonRecord } from './program-day.js';
import { isUsualWeek } from './week-kind.js';

/** How many days a week a program trains (app/lib/domain/plan/day_range.dart). */

const WEEK = 7;

const slotsOf = (day: JsonRecord) => records(day['slots']);
const isTraining = (day: JsonRecord) => slotsOf(day).length > 0;

const rangeOf = (counts: readonly number[]): DayRange => {
  const trained = counts.filter((count) => count > 0);
  return trained.length === 0
    ? { fewest: 0, most: 0 }
    : { fewest: Math.min(...trained), most: Math.max(...trained) };
};

/** The ids of the days with an exercise in each week; one set for a program without weeks. */
const trainedByWeek = (program: JsonRecord): Set<unknown>[] =>
  Array.from(
    { length: weekCount(program) },
    (_, index) =>
      new Set(
        programDays(program)
          .filter((day) => slotsOf(day).some((slot) => isInWeek(slot, index + 1)))
          .map((day) => day['id']),
      ),
  );

/**
 * How many calendar days one week of the plan takes where that is not seven: its cycle is longer
 * than a week, has its days of rest in it and is trained whole every time.
 */
export function cycleDaysOf(program: JsonRecord, weeks = trainedByWeek(program)): number | null {
  const days = programDays(program);
  const training = days.filter(isTraining).length;
  const isOwnCycle =
    days.length > WEEK && training < days.length && weeks.every(({ size }) => size === training);
  return isOwnCycle ? days.length : null;
}

/**
 * The part of the schedule a week uses: weeks that alternate between two splits each have seven
 * days of their own in it (app/lib/domain/plan/week_schedule.dart).
 */
export function scheduleOfWeek(program: JsonRecord, trained: ReadonlySet<unknown>): JsonRecord[] {
  const schedule = records(program['schedule']);
  const names = (days: readonly JsonRecord[], ids: ReadonlySet<unknown>) =>
    days.some((entry) => ids.has(entry['day']));
  if (schedule.length <= WEEK || !names(schedule, trained)) return schedule;
  const all = new Set(
    programDays(program)
      .filter(isTraining)
      .map((day) => day['id']),
  );
  return Array.from({ length: Math.ceil(schedule.length / WEEK) }, (_, index) =>
    schedule.slice(index * WEEK, (index + 1) * WEEK),
  )
    .filter((seven) => names(seven, trained) || !names(seven, all))
    .flat();
}

function perWeek(program: JsonRecord, trained: ReadonlySet<unknown>, cycle: number | null) {
  const schedule = scheduleOfWeek(program, trained);
  const scheduled = schedule.filter((entry) => trained.has(entry['day'])).length;
  const counts: number[] = [];
  if (scheduled > 0) counts.push(Math.round((scheduled * WEEK) / schedule.length));
  else if (cycle === null) counts.push(trained.size);
  if (cycle !== null) counts.push(Math.round((trained.size * WEEK) / cycle));
  return counts;
}

/**
 * The days of the schedule with an exercise in the week, per seven days, or every training day of
 * a week that has none on the schedule: the same number in most programs, `5` to `6` where the
 * weeks differ. A program on a cycle of its own trains more often when the lifter goes by the
 * cycle, so it has both numbers. Deload weeks and those that test the maxima do not count, unless
 * there is no other: it is the usual week the lifter has to find the days for.
 */
export function daysPerWeekOf(program: JsonRecord): DayRange {
  const weeks = trainedByWeek(program);
  const cycle = cycleDaysOf(program, weeks);
  const written = records(program['weeks']);
  const usual = weeks.filter((_, index) => isUsualWeek(written[index]));
  return rangeOf(
    (usual.length > 0 ? usual : weeks).flatMap((trained) => perWeek(program, trained, cycle)),
  );
}
