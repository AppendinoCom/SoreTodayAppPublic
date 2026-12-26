import type { WeekPlan, WeekPlanItem } from '../../api/types';
import type { PlanApi } from './planSave';
import { t } from '../../text/text';

/** A change of this week as `POST /v1/week-plan/changes` takes it. */
export type WeekChange =
  | { type: 'move'; id: string; to: string }
  | { type: 'swap'; day: string; with: string }
  | { type: 'remove'; id: string }
  /** Sets the rest days right after an item was changed on its own. */
  | { type: 'rest_days' };

export interface WeekApi extends PlanApi {
  post<T>(path: string, body: unknown): Promise<T>;
}

export const itemsOf = (week: WeekPlan): WeekPlanItem[] => week.days.flatMap(({ items }) => items);

export const postChange = (api: WeekApi, today: string, change: WeekChange): Promise<WeekPlan> =>
  api.post<WeekPlan>('/v1/week-plan/changes', { today, change });

/**
 * How a change of `week` is taken back; null when it cannot be. Accepting a proposal with a change
 * gives its items other ids, and nothing goes back to a day gone by.
 */
export function undoOf(
  week: WeekPlan,
  change: WeekChange,
): ((api: WeekApi) => Promise<unknown>) | null {
  const { today } = week;
  if (change.type === 'swap') return (api) => postChange(api, today, change);
  if (change.type === 'rest_days') return null;
  const item = itemsOf(week).find(({ id }) => id === change.id);
  if (!item || item.is_proposed || (change.type === 'move' && item.day < today)) return null;
  if (change.type === 'move') return (api) => postChange(api, today, { ...change, to: item.day });
  const { id, day, kind, sort_order, document } = item;
  // The minutes it took over were never its own: they are worked out again with the week.
  const minutes = item.added_minutes > 0 ? (document.minutes ?? 0) - item.added_minutes : null;
  const body = {
    day,
    kind,
    sort_order,
    document: minutes === null ? document : { ...document, minutes },
  };
  return async (api) => {
    await api.put(`/v1/planned-sessions/${encodeURIComponent(id)}`, body);
    await postChange(api, today, { type: 'rest_days' });
  };
}

export const CHANGE_NOTICE: Record<Exclude<WeekChange['type'], 'rest_days'>, string> = {
  move: t('Moved'),
  swap: t('Days swapped'),
  remove: t('Removed from the plan'),
};
