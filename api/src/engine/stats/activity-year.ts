import { localWeekStart, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { addDays } from '../plan/week-plan.js';
import { countsAsActivity, dayOfWorkout, sumBy, type LogWorkout } from './log.js';
import { daysBetween } from './period.js';
import { isWorkSet } from './sets.js';

/**
 * The activity map (the app's `activity.dart` and `activity_year.dart`): every training day shaded
 * by its work sets, the figures of a year and the runs of weeks. Pinned by `fixtures/activity-year.json`.
 */

/** Shades of the map: none, then four steps of more sets. */
export const ACTIVITY_LEVELS = 5;

export interface DayActivity {
  day: string;
  workoutIds: string[];
  /** Work sets; warm-ups are not counted. */
  sets: number;
  /** 0 to 4. */
  level: number;
}

export interface ActivityLog {
  /** The training days, oldest first. */
  days: DayActivity[];
  /** The least sets of each of the shades 2, 3 and 4. */
  thresholds: [number, number, number];
}

export interface ActivityYear {
  year: number;
  /** The columns of the map: every week with a day of the year, oldest first. */
  weekStarts: string[];
  workouts: number;
  trainingDays: number;
  /** The most weeks in a row with a workout on a day of this year. */
  longestRun: number;
  /** Workouts per week over the part of the year the lifter has been training. */
  averagePerWeek: number;
}

/** The first, second and third quartile, nearest rank, of all training days there are. */
function quartiles(sets: readonly number[]): [number, number, number] {
  const sorted = [...sets].sort((a, b) => a - b);
  if (sorted.length === 0) return [0, 0, 0];
  const at = (share: number) =>
    sorted[Math.min(sorted.length - 1, Math.floor(share * sorted.length))] as number;
  return [at(0.25), at(0.5), at(0.75)];
}

/** When every training day had as many sets, they all get the middle shade of training. */
function levelOf(sets: number, [first, second, third]: ActivityLog['thresholds']): number {
  if (first === third) return 3;
  return 1 + [first, second, third].filter((threshold) => sets >= threshold).length;
}

const workSetsOf = (workout: LogWorkout): number =>
  sumBy(workout.exercises, (exercise) => exercise.sets.filter(isWorkSet).length);

export function activityLog(
  workouts: readonly LogWorkout[],
  calendar: LifterCalendar,
): ActivityLog {
  const days = new Map<string, Omit<DayActivity, 'level'>>();
  for (const workout of workouts) {
    if (!countsAsActivity(workout)) continue;
    const day = dayOfWorkout(workout, calendar);
    const known = days.get(day) ?? { day, workoutIds: [], sets: 0 };
    known.workoutIds.push(workout.id);
    known.sets += workSetsOf(workout);
    days.set(day, known);
  }
  const all = [...days.values()].sort((a, b) => (a.day < b.day ? -1 : 1));
  const thresholds = quartiles(all.map((day) => day.sets));
  return { days: all.map((day) => ({ ...day, level: levelOf(day.sets, thresholds) })), thresholds };
}

/** The first days of the weeks with a training day. */
export const trainedWeeks = (days: readonly { day: string }[], calendar: LifterCalendar) =>
  new Set(days.map(({ day }) => localWeekStart(day, calendar)));

/** The most of `weekStarts` in a row that are in `trained`, and where that run ends. */
export function longestRun(
  weekStarts: readonly string[],
  trained: ReadonlySet<string>,
): { weeks: number; endsWith: string | null } {
  let best: { weeks: number; endsWith: string | null } = { weeks: 0, endsWith: null };
  let run = 0;
  for (const week of weekStarts) {
    run = trained.has(week) ? run + 1 : 0;
    if (run > best.weeks) best = { weeks: run, endsWith: week };
  }
  return best;
}

/** Every week start from `first` to `last`, both week starts. */
export function weekStartsBetween(first: string, last: string): string[] {
  const starts: string[] = [];
  for (let week = first; week <= last; week = addDays(week, 7)) starts.push(week);
  return starts;
}

function averageOf(workouts: number, year: number, firstDay: string, today: string): number {
  const newYear = `${year}-01-01`;
  const yearsEve = `${year}-12-31`;
  const from = firstDay > newYear ? firstDay : newYear;
  const to = today < yearsEve ? today : yearsEve;
  if (to < from) return 0;
  const days = daysBetween(from, to) + 1;
  return workouts / (days < 7 ? 1 : days / 7);
}

/** How often the lifter trained (the app's `Consistency`): the running week and month, and ever. */
export function workoutCounts(log: ActivityLog, today: string, calendar: LifterCalendar) {
  const week = localWeekStart(today, calendar);
  const month = today.slice(0, 7);
  const count = (days: readonly DayActivity[]) => sumBy(days, (day) => day.workoutIds.length);
  return {
    week: count(log.days.filter(({ day }) => localWeekStart(day, calendar) === week)),
    month: count(log.days.filter(({ day }) => day.startsWith(month))),
    total: count(log.days),
  };
}

/** The year `year` of the log as it stands on `today`. */
export function activityYear(
  log: ActivityLog,
  year: number,
  today: string,
  calendar: LifterCalendar,
): ActivityYear {
  const weekStarts = weekStartsBetween(
    localWeekStart(`${year}-01-01`, calendar),
    localWeekStart(`${year}-12-31`, calendar),
  );
  const own = log.days.filter(({ day }) => day.startsWith(`${year}-`));
  const workouts = sumBy(own, (day) => day.workoutIds.length);
  const first = log.days[0];
  return {
    year,
    weekStarts,
    workouts,
    trainingDays: own.length,
    longestRun: longestRun(weekStarts, trainedWeeks(own, calendar)).weeks,
    averagePerWeek: first === undefined ? 0 : averageOf(workouts, year, first.day, today),
  };
}

/**
 * Weeks in a row with a workout up to the one of `today`. The running week counts once it has a
 * workout and does not break the run before.
 */
export function currentWeekRun(log: ActivityLog, today: string, calendar: LifterCalendar): number {
  const trained = trainedWeeks(log.days, calendar);
  const thisWeek = localWeekStart(today, calendar);
  let week = trained.has(thisWeek) ? thisWeek : addDays(thisWeek, -7);
  let run = 0;
  while (trained.has(week)) {
    run += 1;
    week = addDays(week, -7);
  }
  return run;
}

/** The years the map can show, newest first; just the running one before any workout. */
export function activityYears(log: ActivityLog, today: string): number[] {
  const last = Number(today.slice(0, 4));
  const first = Number((log.days[0]?.day ?? today).slice(0, 4));
  return Array.from({ length: Math.max(1, last - first + 1) }, (_, i) => last - i);
}
