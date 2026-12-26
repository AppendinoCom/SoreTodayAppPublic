import { formatNumber } from '../lib/format';
import { t } from './text';

/** How many there are of a thing. Each is a message of its own: languages count differently. */
type Count = (count: number) => string;

export const countOfSets: Count = (count) =>
  t('{count, plural, one{{count} set} other{{count} sets}}', { count });

export const countOfWarmups: Count = (count) =>
  t('{count, plural, one{{count} warm-up} other{{count} warm-ups}}', { count });

export const countOfReps: Count = (count) =>
  t('{count, plural, one{{count} rep} other{{count} reps}}', { count });

export const countOfExercises: Count = (count) =>
  t('{count, plural, one{{count} exercise} other{{count} exercises}}', { count });

export const countOfWorkouts: Count = (count) =>
  t('{count, plural, one{{count} workout} other{{count} workouts}}', { count });

export const countOfRoutines: Count = (count) =>
  t('{count, plural, one{{count} routine} other{{count} routines}}', { count });

export const countOfPrograms: Count = (count) =>
  t('{count, plural, one{{count} program} other{{count} programs}}', { count });

export const countOfRecords: Count = (count) =>
  t('{count, plural, one{{count} record} other{{count} records}}', { count });

export const countOfDays: Count = (count) =>
  t('{count, plural, one{{count} day} other{{count} days}}', { count });

export const countOfWeeks: Count = (count) =>
  t('{count, plural, one{{count} week} other{{count} weeks}}', { count });

export const countOfMonths: Count = (count) =>
  t('{count, plural, one{{count} month} other{{count} months}}', { count });

export const countOfCycles: Count = (count) =>
  t('{count, plural, one{{count} cycle} other{{count} cycles}}', { count });

export const countOfSessions: Count = (count) =>
  t('{count, plural, one{{count} session} other{{count} sessions}}', { count });

/** Sets that may be halves, to one decimal: `2.5 sets`. */
export const countOfPartSets: Count = (count) =>
  t('{count, plural, one{{sets} set} other{{sets} sets}}', { count, sets: formatNumber(count) });
