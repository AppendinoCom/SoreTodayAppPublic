import type { CatalogPlan } from '../../api/types';
import type { PlanUnit } from '../../editor/planUnit';
import { formatDayRange, formatDaysAWeek } from '../../lib/format';
import type { PlanAudience, PlanCriterion, PlanFilter, PlanLevel, PlanType } from './planFilter';
import { countOfWeeks } from '../../text/counts';
import { orList } from '../../text/lists';
import { inSentence, t } from '../../text/text';

export const TYPE_NAME: Record<PlanType, string> = {
  program: t('Programs'),
  specialization: t('One muscle group'),
  routines: t('Routines'),
};

export const LEVEL_NAME: Record<PlanLevel, string> = {
  beginner: t('Beginner'),
  intermediate: t('Intermediate'),
  advanced: t('Advanced'),
};

export const AUDIENCE_NAME: Record<PlanAudience, string> = { women: t('Women'), men: t('Men') };

/** What one plan is, in the column of a table. */
export function kindText(plan: Pick<CatalogPlan, 'form' | 'type'>): string {
  if (plan.form === 'starter_routine') return t('Routine');
  return plan.type === 'program' ? t('Program') : TYPE_NAME[plan.type];
}

/** What the weeks of a plan are called: a cycle where one takes ten days, not seven. */
export const unitOf = ({ cycle_days: days }: Pick<CatalogPlan, 'cycle_days'>): PlanUnit =>
  days === null ? 'Week' : 'Cycle';

/** `10 weeks`, `10 cycles of 10 days`; nothing for a plan without weeks. */
export function lengthText({ weeks, cycle_days: days }: CatalogPlan): string {
  if (weeks === 0) return '';
  if (days === null) return countOfWeeks(weeks);
  return t(
    '{cycles, plural, one{{cycles} cycle} other{{cycles} cycles}} of {days, plural, one{{days} day} other{{days} days}}',
    { cycles: weeks, days },
  );
}

/** `4`, or `5–6` where the weeks differ. */
export const daysText = ({ days_per_week: days }: CatalogPlan): string =>
  days === null ? '' : formatDayRange(days);

/** `Intermediate`, `Intermediate to advanced` or `All levels`; a plan's levels are neighbours. */
export function levelsText({ levels }: Pick<CatalogPlan, 'levels'>): string {
  const [first] = levels;
  const last = levels.at(-1);
  if (first === undefined || last === undefined) return '';
  if (levels.length === 3) return t('All levels');
  if (first === last) return LEVEL_NAME[first];
  return t('{from} to {to}', {
    from: LEVEL_NAME[first],
    to: inSentence(LEVEL_NAME[last]),
  });
}

/** `Women` or `Men`; a plan for everyone does not say so. */
export const audienceText = ({ audience }: Pick<CatalogPlan, 'audience'>): string =>
  audience === 'all' ? '' : AUDIENCE_NAME[audience];

const madeFor = (audience: PlanAudience): string =>
  audience === 'women' ? t('For women') : t('For men');

/** What a plan is chosen by in one line: `10 weeks · 5 days a week · Beginner · For women`. */
export function factsText(plan: CatalogPlan): string {
  return [
    lengthText(plan),
    plan.days_per_week && formatDaysAWeek(plan.days_per_week),
    levelsText(plan),
    plan.audience === 'all' ? '' : madeFor(plan.audience),
  ]
    .filter(Boolean)
    .join(' · ');
}

/** Where the lifter has it already. */
export const ownedText = ({ type }: Pick<CatalogPlan, 'type'>): string =>
  type === 'routines' ? t('In your routines') : t('In your programs');

export const plansText = (count: number): string =>
  t('{count, plural, one{{count} plan} other{{count} plans}}', { count });

/** `Programs`, `Programs or routines`, `2, 3 or 4`. */
const either = (parts: readonly string[]): string =>
  orList(parts.map((part, index) => (index === 0 ? part : inSentence(part))));

/** What the filter asks about one thing: `Beginner or intermediate`, `3 or 4 days a week`. */
export function criterionText(filter: PlanFilter, criterion: PlanCriterion): string {
  switch (criterion) {
    case 'query':
      return `“${filter.query.trim()}”`;
    case 'type':
      return either(filter.types.map((type) => TYPE_NAME[type]));
    case 'days':
      return t('{most, plural, other{{days} days a week}}', {
        days: either(filter.days.map(String)),
        most: Math.max(...filter.days),
      });
    case 'level':
      return either(filter.levels.map((level) => LEVEL_NAME[level]));
    case 'audience':
      return filter.audience === null ? '' : madeFor(filter.audience);
  }
}
