import type { Workout } from '../api/types';
import type { ProgramDocument } from '../editor/model';
import { runName, weekName, type PlanUnit } from '../editor/planUnit';
import { weekKindOf } from '../editor/program';
import { planText, routineText } from '../text/planTexts';
import { t } from '../text/text';

/**
 * What a workout is called, as in the app (app/lib/domain/stats/workout_names.dart and the
 * history card): the name of its program day, which a week may have renamed; else the name a
 * free workout carries; else "Free workout" for a free one and "Workout" for a program day whose
 * program is no longer known.
 */
export function programDayName(
  programs: ReadonlyMap<string, ProgramDocument>,
  workout: Pick<Workout, 'program_id' | 'week_number' | 'day_id'>,
): string | null {
  if (!workout.program_id || !workout.day_id) return null;
  const program = programs.get(workout.program_id);
  const day = program?.days.find((candidate) => candidate.id === workout.day_id);
  if (!program || !day) return null;
  const week = workout.week_number ?? 0;
  const weeks = program.weeks ?? [];
  const renamed = week >= 1 && week <= weeks.length ? weeks[week - 1]?.dayNames?.[day.id] : null;
  return renamed ?? day.name;
}

export function workoutTitle(
  programs: ReadonlyMap<string, ProgramDocument>,
  workout: Pick<Workout, 'program_id' | 'week_number' | 'day_id' | 'name'>,
): string {
  const day = programDayName(programs, workout);
  if (day) return planText(day);
  const name = workout.name?.trim() ?? '';
  if (name) return routineText(name);
  return workout.program_id ? t('Workout') : t('Free workout');
}

/**
 * "Cycle 1 · Week 6" for a program workout, as on the app's history card, "Run 1 · Cycle 6" where
 * the program counts in cycles; null otherwise.
 */
export function workoutPosition(
  workout: Pick<Workout, 'cycle' | 'week_number'>,
  unit: PlanUnit,
): string | null {
  if (workout.week_number == null) return null;
  return `${runName(unit, workout.cycle ?? 1)} · ${weekName(unit, workout.week_number)}`;
}

export type EasyWeek = 'intro' | 'deload';

/** What the app calls an easy week and says of a workout done in one (`weekKindHistoryNote`). */
export const EASY_WEEK = {
  intro: {
    name: t('Intro'),
    tone: 'bl',
    note: t('Done in an intro week: not counted as progress.'),
  },
  deload: {
    name: t('Deload'),
    tone: 'warn',
    note: t('Done in a deload week: not counted as progress.'),
  },
} as const;

/** The easy week a workout was done in, by its program as it is now; null for any other. */
export function easyWeekOf(
  programs: ReadonlyMap<string, ProgramDocument>,
  { program_id: id, week_number: number }: Pick<Workout, 'program_id' | 'week_number'>,
): EasyWeek | null {
  const week = number ? programs.get(id ?? '')?.weeks?.[number - 1] : undefined;
  const kind = week ? weekKindOf(week) : 'normal';
  return kind === 'normal' ? null : kind;
}
