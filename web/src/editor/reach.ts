import { lowerWeekName, type PlanUnit } from './planUnit';
import type { WeekScope } from './programResolve';
import { t } from '../text/text';

/**
 * Which weeks a change of a day reaches, as the app asks (`app/lib/domain/plan/edit/edit_reach.dart`).
 */
export type Reach = 'this' | 'from' | 'all';

/** The weeks from 1 a change made in `week` of `count` goes to; a program without weeks has one. */
export function weeksInReach(reach: Reach, week: number, count: number): number[] {
  if (count === 0) return [1];
  if (reach === 'this') return [week];
  const first = reach === 'from' ? week : 1;
  return Array.from({ length: count - first + 1 }, (_, index) => first + index);
}

/** The reaches worth asking about: none in a program of one week. */
export function reachChoices(week: number, count: number): Reach[] {
  if (count <= 1) return [];
  return week > 1 && week < count ? ['this', 'from', 'all'] : ['this', 'all'];
}

/** A program not started changes everywhere; a started one keeps the weeks already done. */
export function defaultReach(week: number, count: number, running: boolean): Reach {
  if (!running || week <= 1) return 'all';
  return week < count ? 'from' : 'this';
}

/** The reach asked for, or the nearest one the week offers. */
export function fittingReach(reach: Reach, week: number, count: number): Reach {
  const choices = reachChoices(week, count);
  if (choices.length === 0) return 'all';
  return choices.includes(reach) ? reach : week === 1 ? 'all' : 'this';
}

export function reachLabel(reach: Reach, week: number, unit: PlanUnit = 'Week'): string {
  if (reach === 'this')
    return t('Only {unit, select, Cycle{cycle} other{week}} {week}', { unit, week });
  return reach === 'from'
    ? t('From {unit, select, Cycle{cycle} other{week}} {week} on', { unit, week })
    : t('Every {unit, select, Cycle{cycle} other{week}}', { unit });
}

/** The weeks a change goes to in the narrow editor: the picked one, it and the later ones, or all. */
export const scopeWeeks = (
  scope: WeekScope,
  onwards: boolean,
  count: number,
): WeekScope | number[] =>
  scope !== 'all' && onwards && reachChoices(scope, count).includes('from')
    ? weeksInReach('from', scope, count)
    : scope;

/** What of the program a change goes to, inside a sentence: `week 3`, `from week 3 on`. */
export function scopeText(scope: WeekScope, weeks: WeekScope | number[], unit: PlanUnit): string {
  if (scope === 'all') return t('all {unit, select, Cycle{cycles} other{weeks}}', { unit });
  return Array.isArray(weeks)
    ? t('from {unit, select, Cycle{cycle} other{week}} {week} on', { unit, week: scope })
    : lowerWeekName(unit, scope);
}
