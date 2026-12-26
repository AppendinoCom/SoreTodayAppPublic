import type { WeekPlan, WeekPlanItem } from '../../api/types';
import { formatLongDay } from '../../lib/format';
import { plannedStart } from '../../live/start/plannedStart';
import { smartPath } from '../../smart/smartPath';
import type { MenuItem } from '../../ui/Menu';
import type { WeekChange } from './weekChange';
import { t } from '../../text/text';

/** What the menus of the week do. */
export interface WeekMenuActions {
  change: (change: Exclude<WeekChange, { type: 'rest_days' | 'remove' }>) => void;
  remove: (item: WeekPlanItem) => void;
  mark: (item: WeekPlanItem, mark: { done?: boolean; skipped?: boolean }) => void;
  /** Opens a page; null for a coach, who does not train the client's workouts. */
  open: ((path: string) => void) | null;
}

const headed = (heading: string, items: MenuItem[]): MenuItem[] =>
  items.map((item, index) => (index === 0 ? { ...item, heading } : item));

/** The days of the week from today on, other than `day`. */
export const daysAhead = (week: WeekPlan, day: string): string[] =>
  week.days.map((other) => other.day).filter((other) => other >= week.today && other !== day);

/** The lifter's word on an item of their own: done, skipped, or neither after all. */
function markItems(item: WeekPlanItem, week: WeekPlan, { mark }: WeekMenuActions): MenuItem[] {
  const { activity } = item.document;
  if (!item.is_own || !activity || item.kind === 'rest') return [];
  if (activity.done || activity.skipped)
    return [{ label: t('Not done yet'), onSelect: () => mark(item, {}) }];
  if (item.status === 'done') return [];
  return [
    ...(item.day <= week.today
      ? [{ label: t('Mark as done'), onSelect: () => mark(item, { done: true }) }]
      : []),
    { label: t('Skip it'), onSelect: () => mark(item, { skipped: true }) },
  ];
}

/** A look at today's Smart workout, and a hand in it, before it is started. */
function smartItems(item: WeekPlanItem, week: WeekPlan, { open }: WeekMenuActions): MenuItem[] {
  if (open === null || item.status !== 'today' || item.is_proposed) return [];
  const start = plannedStart(item, week.today, null);
  if (start?.from !== 'smart') return [];
  return [{ label: t('See the workout'), onSelect: () => open(smartPath(start)) }];
}

/** What can happen to an item from its row; empty when nothing can. */
export function itemMenu(item: WeekPlanItem, week: WeekPlan, actions: WeekMenuActions): MenuItem[] {
  const marks = [...smartItems(item, week, actions), ...markItems(item, week, actions)];
  const moves = item.can_move
    ? headed(
        t('Move to'),
        daysAhead(week, item.day).map((to) => ({
          label: formatLongDay(to),
          onSelect: () => actions.change({ type: 'move', id: item.id, to }),
        })),
      )
    : [];
  const isRemovable = week.is_current && item.status !== 'skipped' && item.status !== 'done';
  const isRest = item.kind === 'rest' && !item.is_own;
  const remove: MenuItem[] =
    isRemovable && !isRest
      ? [
          {
            label: item.document.seriesId ? t('Remove just this one') : t('Remove from the plan'),
            danger: true,
            ruled: marks.length + moves.length > 0,
            onSelect: () => actions.remove(item),
          },
        ]
      : [];
  return [...marks, ...moves, ...remove];
}

/** The days a whole day may trade with; two empty ones have nothing to trade, a coach plans by hand. */
export function swapMenu(day: string, week: WeekPlan, actions: WeekMenuActions): MenuItem[] {
  if (!week.is_current || week.is_managed || day < week.today) return [];
  const holds = (at: string) =>
    week.days.some((other) => other.day === at && other.items.length > 0);
  const others = daysAhead(week, day).filter((other) => holds(day) || holds(other));
  return headed(
    t('Swap with'),
    others.map((other) => ({
      label: formatLongDay(other),
      onSelect: () => actions.change({ type: 'swap', day, with: other }),
    })),
  );
}
