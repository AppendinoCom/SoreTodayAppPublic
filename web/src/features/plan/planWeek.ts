import type { PlannedSession, WeekPlanItem } from '../../api/types';
import type { CardioCatalogue, CardioWeek } from '../../cardio/types';
import { addDays, startOfWeek, weekDays } from '../../lib/format';
import { blankForm, isCardioPick, type Choice, type PlanForm } from './planItem';

/** The day a week's cardio is counted from: today in this week, its start ahead, its end behind. */
export function cardioDayOf(weekStart: string, today: string): string {
  if (weekStart === startOfWeek(today)) return today;
  return weekStart > today ? weekStart : addDays(weekStart, 6);
}

/** What the lifter would not plan over: the planner's rest day and its proposal make room. */
const isTaken = (item: Pick<WeekPlanItem, 'kind' | 'is_own' | 'is_proposed'>): boolean =>
  item.is_own || (item.kind !== 'rest' && !item.is_proposed);

/**
 * The first day from today on with nothing planned, else the first one still to come; null for a
 * week that is over.
 */
export function freeDay(
  weekStart: string,
  today: string,
  items: readonly Pick<WeekPlanItem, 'day' | 'kind' | 'is_own' | 'is_proposed'>[],
): string | null {
  const ahead = weekDays(weekStart).filter((day) => day >= today);
  const taken = new Set(items.filter(isTaken).map(({ day }) => day));
  return ahead.find((day) => !taken.has(day)) ?? ahead[0] ?? null;
}

type Suggestion = NonNullable<CardioWeek['suggestion']>;

/** The form with the session the week lacks. */
export const withSuggestion = (form: PlanForm, suggestion: Suggestion): PlanForm => ({
  ...form,
  pick: suggestion.activity ?? (isCardioPick(form.pick) ? form.pick : 'run'),
  minutes: String(suggestion.minutes),
  distance: '',
  effort: suggestion.effort,
  built: false,
});

export const newItemPath = (day: string, suggestion?: Suggestion | null): string => {
  const query = new URLSearchParams({ day });
  if (suggestion) {
    if (suggestion.activity) query.set('activity', suggestion.activity);
    query.set('minutes', String(suggestion.minutes));
    query.set('effort', suggestion.effort);
  }
  return `/workouts/plan/new?${query}`;
};

export const itemPagePath = ({ id, day }: Pick<PlannedSession, 'id' | 'day'>): string =>
  `/workouts/plan/${encodeURIComponent(id)}?day=${day}`;

/** A new item as its link asks for it. */
export function formOfLink(query: URLSearchParams, day: string, catalogue: CardioCatalogue) {
  const form = blankForm(day);
  const activity = catalogue.activities.find(({ id }) => id === query.get('activity'));
  const minutes = Number(query.get('minutes'));
  const effort = query.get('effort');
  return {
    ...form,
    ...(activity && { pick: activity.id as Choice }),
    ...(minutes > 0 && minutes <= 1440 && { minutes: String(Math.round(minutes)) }),
    ...((effort === 'easy' || effort === 'hard') && { effort }),
  } as PlanForm;
}
