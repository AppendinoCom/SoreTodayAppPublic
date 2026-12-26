import type { LiveExercise, LiveWorkout } from '../api/types';
import { dayString, formatPastDay } from '../lib/format';
import { routineText } from '../text/planTexts';
import { t } from '../text/text';

/** "Last time Thu, Dec 18, week 3"; null while it is not known, right after adding one offline. */
export function lastTimeText({ last_time: last }: LiveExercise): string | null {
  if (last === undefined) return null;
  if (last === null) return t('First time on this exercise');
  const day = formatPastDay(dayString(new Date(last.at)));
  return last.week === null
    ? t('Last time {day}', { day })
    : t('Last time {day}, week {week}', { day, week: last.week });
}

/** How the exercise stands to the plan of its program day; null for one of the plan. */
export function planStandingOf(
  exercise: LiveExercise,
  workout: Pick<LiveWorkout, 'is_free'>,
): string | null {
  if (exercise.swapped) return t('Alternative');
  return !workout.is_free && exercise.slot === null ? t('Outside the plan') : null;
}

/** What the workout is called; intervals eased for Readiness go by what they are now. */
export function workoutTitle({ name, readiness }: Pick<LiveWorkout, 'name' | 'readiness'>): string {
  const change = readiness?.cardio_change;
  return change?.intervals
    ? t('Steady · zone {zone}', { zone: change.zone })
    : name === null
      ? t('Workout')
      : routineText(name);
}
