import type { BodyRecovery, WeekPlan } from '../../api/types';
import { formatWeekday, parseDay } from '../../lib/format';
import type { PlanNames } from '../../programs/plannedName';
import { muscleName } from '../../stats/words';
import { itemTitle } from './homeWeek';
import { t } from '../../text/text';

/** The lines around the week on Home: what it adds up to, what was missed, what still recovers. */

function liftingPart({ totals }: WeekPlan, isCycle: boolean): string | null {
  const { lifting_days_done: done, lifting_days: all, program_week: week } = totals;
  if (all === 0) return null;
  // Ten days are no week: the days of the program count towards its cycle.
  if (week !== null && isCycle)
    return t('{done} of {all, plural, one{{all} workout} other{{all} workouts}} this cycle', {
      done,
      all,
    });
  // A week of the program may have begun before this one.
  if (week !== null)
    return t(
      'Week {week}: {done} of {all, plural, one{{all} lifting day} other{{all} lifting days}}',
      { week, done, all },
    );
  return done === all
    ? t('{count, plural, one{{count} lifting day} other{{count} lifting days}}', { count: done })
    : t('{done} of {all, plural, one{{all} lifting day} other{{all} lifting days}}', {
        done,
        all,
      });
}

function cardioPart({ totals }: WeekPlan): string | null {
  const { cardio_minutes_done: done, cardio_minutes_target: target } = totals;
  if (target !== null && target > 0) return t('{done} of {target} min cardio', { done, target });
  return done > 0 ? t('{done} min cardio', { done }) : null;
}

/** `2 of 4 lifting days · 45 of 90 min cardio`; null for a week with nothing in it. */
export function weekSumText(week: WeekPlan, isCycle: boolean): string | null {
  const parts = [liftingPart(week, isCycle), cardioPart(week)].filter((part) => part !== null);
  return parts.length === 0 ? null : parts.join(' · ');
}

/** What yesterday left undone, by name; null when nothing. */
export function missedText(
  { missed_yesterday: missed }: Pick<WeekPlan, 'missed_yesterday'>,
  names: PlanNames,
): string | null {
  const titles = missed.map(({ kind, document }) =>
    itemTitle({ id: '', day: '', status: 'missed', kind, document }, names),
  );
  return titles.length === 0 ? null : titles.join(', ');
}

const DAY = 86_400_000;

function readyWords(readyOn: string | null, today: string): string {
  if (readyOn === null) return t('ready soon');
  const days = Math.round((parseDay(readyOn).getTime() - parseDay(today).getTime()) / DAY);
  if (days <= 0) return t('ready later today');
  return days === 1
    ? t('ready tomorrow')
    : t('ready {weekday}', { weekday: formatWeekday(readyOn) });
}

/** The muscles the most tired and when each is ready: `Quads` `ready Saturday`. */
export const recoveringOf = ({ tired }: BodyRecovery, today: string, limit = 2) =>
  tired.slice(0, limit).map(({ muscle, ready_on: readyOn }) => ({
    muscle,
    name: muscleName(muscle),
    ready: readyWords(readyOn, today),
  }));
