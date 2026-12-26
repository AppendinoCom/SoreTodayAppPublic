import { isWorkSet, type SetFacts } from './sets.js';
import { UTC_CALENDAR, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { weekOf } from './weekly-volume.js';

/** An exercise of a workout as the cardio totals read it. */
export interface CardioExercise {
  /** The workout's start, ISO. */
  startedAt: string;
  exerciseId: string;
  sets: readonly SetFacts[];
}

export interface CardioTotal {
  exerciseId: string;
  /** Workouts in which the exercise covered a distance or a time. */
  sessions: number;
  seconds: number;
  meters: number;
}

export interface CardioWeek {
  /** The first day of the lifter's week, `2026-11-30`. */
  weekStart: string;
  seconds: number;
  meters: number;
  exercises: CardioTotal[];
}

/**
 * Whether an exercise was done as cardio: at least one work set covers a distance (the app logs
 * every cardio set with one, even 0 m on a machine without a counter).
 */
export function isCardio(sets: readonly SetFacts[]): boolean {
  return sets.some((set) => isWorkSet(set) && set.meters !== null);
}

/**
 * Time and distance of cardio per week of the lifter's calendar and exercise. Warm-ups count
 * nothing; strength exercises are left out. Weeks with cardio and every week of `every`, oldest
 * first; exercises by most time.
 */
export function weeklyCardio(
  exercises: readonly CardioExercise[],
  calendar: LifterCalendar = UTC_CALENDAR,
  every: readonly string[] = [],
): CardioWeek[] {
  const weeks = new Map<string, Map<string, CardioTotal>>();
  for (const start of every) weeks.set(start, new Map());
  for (const exercise of exercises) {
    if (!isCardio(exercise.sets)) continue;
    const work = exercise.sets.filter(isWorkSet);
    const week = weekOf(exercise.startedAt, calendar);
    const totals = weeks.get(week) ?? new Map<string, CardioTotal>();
    weeks.set(week, totals);
    const total = totals.get(exercise.exerciseId) ?? {
      exerciseId: exercise.exerciseId,
      sessions: 0,
      seconds: 0,
      meters: 0,
    };
    total.sessions += 1;
    total.seconds += work.reduce((sum, set) => sum + (set.seconds ?? 0), 0);
    total.meters += work.reduce((sum, set) => sum + (set.meters ?? 0), 0);
    totals.set(exercise.exerciseId, total);
  }
  return [...weeks.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([weekStart, totals]) => {
      const list = [...totals.values()].sort(
        (a, b) => b.seconds - a.seconds || a.exerciseId.localeCompare(b.exerciseId),
      );
      return {
        weekStart,
        seconds: list.reduce((sum, t) => sum + t.seconds, 0),
        meters: list.reduce((sum, t) => sum + t.meters, 0),
        exercises: list,
      };
    });
}
