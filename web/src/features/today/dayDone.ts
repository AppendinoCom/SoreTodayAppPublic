import type { RecentTraining, TodayPlan, WeekPlan, Workout } from '../../api/types';
import { dayString, formatMinutes } from '../../lib/format';
import { formatWeightOf } from '../../prefs/appPrefs';
import { distanceText, type Units } from '../../stats/words';
import { workoutPath } from '../../stats/opens';
import type { HomeItem } from './homeWeek';
import { countOfSets } from '../../text/counts';

/** What was trained today, as the app's Today sums it up (its `DaySummary`). */
export interface DayDone {
  sessions: { id: string; title: string; facts: string; to: string }[];
  /** All of them together; null for one alone. */
  total: string | null;
}

type Totals = Pick<
  Workout['totals'],
  'duration_seconds' | 'work_sets' | 'volume' | 'cardio_meters'
>;

/** `52 min · 16 sets · 4,200 kg`, `31 min · 5.2 km`: what there is of it. */
export function factsText(totals: Totals, units: Units): string {
  const minutes = Math.floor((totals.duration_seconds ?? 0) / 60);
  return [
    minutes > 0 && formatMinutes(minutes),
    totals.work_sets > 0 && countOfSets(totals.work_sets),
    totals.volume > 0 && formatWeightOf(totals.volume, units.weight, 0),
    totals.cardio_meters > 0 && distanceText(totals.cardio_meters, units.distance),
  ]
    .filter(Boolean)
    .join(' · ');
}

const sumOf = (totals: readonly Totals[]): Totals => ({
  duration_seconds: totals.reduce((sum, each) => sum + (each.duration_seconds ?? 0), 0),
  work_sets: totals.reduce((sum, each) => sum + each.work_sets, 0),
  volume: totals.reduce((sum, each) => sum + each.volume, 0),
  cardio_meters: totals.reduce((sum, each) => sum + each.cardio_meters, 0),
});

/** The exercises today's workouts set records in; the newest ones may be of days before. */
export const recordNames = (
  { latest_records: latest }: Pick<RecentTraining, 'latest_records'>,
  { sessions }: DayDone,
): string[] => {
  const ofToday = latest.filter((record) => sessions.some(({ id }) => id === record.workout_id));
  return [...new Set(ofToday.map((record) => record.exercise_name ?? record.exercise_id))];
};

const isOn = ({ started_at: at }: Pick<Workout, 'started_at'>, day: string): boolean =>
  dayString(new Date(at)) === day;

export interface DoneContext {
  titleOf: (workout: Workout) => string;
  isCardio: (workout: Workout) => boolean;
  units: Units;
}

/** The finished workouts of the day, first to last; null before the first. */
export function dayDone(
  workouts: readonly Workout[],
  day: string,
  { titleOf, isCardio, units }: DoneContext,
): DayDone | null {
  // A cardio session reads as its time and distance, not as one set.
  const totalsOf = (workout: Workout): Totals =>
    isCardio(workout) ? { ...workout.totals, work_sets: 0 } : workout.totals;
  const done = workouts
    .filter((workout) => workout.completed_at !== null && isOn(workout, day))
    .sort((a, b) => a.started_at.localeCompare(b.started_at));
  if (done.length === 0) return null;
  return {
    sessions: done.map((workout) => ({
      id: workout.id,
      title: titleOf(workout),
      facts: factsText(totalsOf(workout), units),
      to: workoutPath(workout.id),
    })),
    total: done.length === 1 ? null : factsText(sumOf(done.map(totalsOf)), units),
  };
}

/**
 * Whether nothing of today is left once something was trained: no item of the plan still open, no
 * day of the program, no routine of the week. Then what comes next waits for its day, unless it
 * was begun already; a session beside the plan that is going on changes nothing.
 */
export function isDayBehind(
  plan: Pick<TodayPlan, 'program' | 'week_plan'>,
  week: WeekPlan | undefined,
  { items, isAhead }: { items: readonly HomeItem[]; isAhead: boolean },
): boolean {
  const today = week?.days.find(({ day }) => day === week.today);
  if (!week || !today || isAhead || today.program_day !== null) return false;
  if (items.some(({ kind, status }) => kind !== 'rest' && status === 'today')) return false;
  const isRoutineLeft =
    !week.is_accepted &&
    plan.program === null &&
    plan.week_plan.routine_id !== null &&
    today.did?.lifting !== true;
  return !isRoutineLeft;
}
