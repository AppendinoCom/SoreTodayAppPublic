import type { BodyRecovery, TodayPlan, WeekPlan } from '../../api/types';
import { formatWeekday, parseDay } from '../../lib/format';
import { programPlanPath, routinePlanPath } from '../../programs/paths';
import type { PlanNames } from '../../programs/plannedName';
import { isWaiting } from '../../programs/runWaits';
import type { StatusTone } from '../../ui/Status';
import { itemTitle, keptItems, type HomeItem } from './homeWeek';
import { t } from '../../text/text';

/** A rest day on Home, by the rules of the app's Today: what comes next and how the body stands. */

/** The next thing to train after today. */
export interface NextTraining {
  /** "Tomorrow · Thursday", "Friday · in 2 days" or "Next in your program". */
  when: string;
  title: string;
  to: string;
}

const PLAN = '/workouts/plan';

const daysBetween = (from: string, to: string): number =>
  Math.round((parseDay(to).getTime() - parseDay(from).getTime()) / 86_400_000);

export function whenText(today: string, day: string): string {
  const days = daysBetween(today, day);
  const weekday = formatWeekday(day);
  return days === 1
    ? t('Tomorrow · {weekday}', { weekday })
    : t('{weekday} · in {days, plural, one{{days} day} other{{days} days}}', { weekday, days });
}

/**
 * The plan says rest today, or the program leaves the day free while it fills others of the week;
 * once something was trained the day is no rest.
 */
export function isRestDay(week: WeekPlan | undefined): boolean {
  const today = week?.days.find(({ day }) => day === week.today);
  if (!week || !today || today.did !== null) return false;
  const items = keptItems(week).filter(({ day }) => day === week.today);
  if (items.length > 0) return items.every(({ kind }) => kind === 'rest');
  const isProgramWeek = week.days.some(({ program_day: at }) => at !== null);
  return isProgramWeek && today.program_day === null;
}

export interface NextContext {
  program: TodayPlan['program'];
  names: PlanNames;
  /** The lifter's week of routines, which a followed program takes the place of. */
  standing?: TodayPlan['week_plan']['week'] | undefined;
}

interface DayOfProgram {
  programId: string;
  week: number;
  dayId: string;
}

const dayPath = (at: DayOfProgram | null): string =>
  at === null ? PLAN : programPlanPath(at.programId, at.week, at.dayId);

function programDayOf({ document: { strength } }: HomeItem): DayOfProgram | null {
  if (strength?.source !== 'program' || !strength.programId || !strength.dayId) return null;
  return {
    ...{ programId: strength.programId, week: strength.weekNumber ?? 1, dayId: strength.dayId },
  };
}

/** The earliest thing planned after today, else the day the program is up to. */
export function nextTraining(
  week: WeekPlan,
  { program, names, standing = [] }: NextContext,
): NextTraining | null {
  const items = keptItems(week).filter(({ kind, status }) => kind !== 'rest' && status !== 'done');
  for (const { day, program_day: at } of week.days.filter(({ day }) => day > week.today)) {
    const when = whenText(week.today, day);
    if (at) {
      const place = { programId: at.program_id, week: at.week_number, dayId: at.day_id };
      return { when, title: at.name, to: dayPath(place) };
    }
    const item = items.find((entry) => entry.day === day && entry.status !== 'skipped');
    if (item) return { when, title: itemTitle(item, names), to: dayPath(programDayOf(item)) };
    const routineId = !program && standing.find((entry) => entry.day === day)?.routine_id;
    const routine = routineId && names.routineName(routineId);
    if (routine) return { when, title: routine, to: routinePlanPath(routineId) };
  }
  if (!program?.has_next_day || isWaiting(program)) return null;
  const place = {
    ...{ programId: program.program_id, week: program.week_number, dayId: program.day_id },
  };
  return {
    when: t('Next in your program'),
    title: program.day_name ?? program.day_id,
    to: dayPath(place),
  };
}

type Part = BodyRecovery['parts'][number];

export const PART_LABEL: Record<Part['part'], string> = {
  legs: t('Legs'),
  push: t('Chest, shoulders, triceps'),
  pull: t('Back and biceps'),
};

/** From here on a part is fresh, below it only almost (the app's rest day). */
const FRESH = 0.97;

/** "Fresh", "Almost fresh", "Ready tomorrow", "Ready Saturday". */
export function readyText(part: Part, today: string): { label: string; tone: StatusTone } {
  if (part.ready_on === null)
    return part.freshness >= FRESH
      ? { label: t('Fresh'), tone: 'ok' }
      : { label: t('Almost fresh'), tone: 'ac' };
  const days = daysBetween(today, part.ready_on);
  if (days <= 0) return { label: t('Ready later today'), tone: 'warn' };
  return {
    label:
      days === 1
        ? t('Ready tomorrow')
        : t('Ready {weekday}', { weekday: formatWeekday(part.ready_on) }),
    tone: 'warn',
  };
}
