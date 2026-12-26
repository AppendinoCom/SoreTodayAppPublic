import { addDays, weekStart } from '../plan/week-plan.js';
import { byDayAndOrder, isFixed, isRest, type PlanItem } from './item.js';

/** Changes of a planned week (the app's `week_edits.dart`). */

const isSameWeek = (a: string, b: string): boolean => weekStart(a) === weekStart(b);

/** Whether an item may go to `to`: within its week, not into the past, not onto its own day. */
export const canMoveItem = (item: PlanItem, to: string, today: string): boolean =>
  !isRest(item) && item.day !== to && isSameWeek(item.day, to) && to >= today;

/** The place after what a day has. */
export const nextOrder = (week: readonly PlanItem[], day: string): number =>
  Math.max(
    0,
    ...week
      .filter((item) => item.day === day && !isRest(item))
      .map(({ sort_order }) => sort_order + 1),
  );

/** The week with one item moved after what the other day has; unchanged when it may not go. */
export function moveItem(
  week: readonly PlanItem[],
  id: string,
  to: string,
  today: string,
): PlanItem[] {
  const item = week.find((candidate) => candidate.id === id);
  if (item === undefined || !canMoveItem(item, to, today)) return [...week];
  const sort_order = nextOrder(week, to);
  return week.map((other) => (other === item ? { ...item, day: to, sort_order } : other));
}

/** Whether two days may trade what they hold: both today or later in the same week. */
export const canSwapDays = (a: string, b: string, today: string): boolean =>
  a !== b && isSameWeek(a, b) && a >= today && b >= today;

export function swapDays(
  week: readonly PlanItem[],
  a: string,
  b: string,
  today: string,
): PlanItem[] {
  if (!canSwapDays(a, b, today)) return [...week];
  return week.map((item) => {
    if (item.day === a) return { ...item, day: b };
    return item.day === b ? { ...item, day: a } : item;
  });
}

export const removeItem = (week: readonly PlanItem[], id: string): PlanItem[] =>
  week.filter((item) => item.id !== id);

/** The week with an item added after what its day has. */
export const addItem = (week: readonly PlanItem[], item: PlanItem): PlanItem[] => [
  ...week,
  { ...item, sort_order: nextOrder(week, item.day) },
];

/**
 * The week with its rest days set right: a day from today on with nothing planned and nothing done
 * gets one made by `restOn`; a day with something planned loses its. Days gone and the rest days
 * the lifter keeps are left as they are.
 */
export function withRestDays(
  week: readonly PlanItem[],
  today: string,
  busy: ReadonlySet<string>,
  restOn: (day: string) => PlanItem,
): PlanItem[] {
  const planned = new Set(week.filter((item) => !isRest(item)).map(({ day }) => day));
  const kept = week.filter(
    (item) => !isRest(item) || isFixed(item) || item.day < today || !planned.has(item.day),
  );
  const resting = new Set(kept.filter(isRest).map(({ day }) => day));
  const monday = weekStart(today);
  const empty = Array.from({ length: 7 }, (_, i) => addDays(monday, i)).filter(
    (day) => day >= today && !planned.has(day) && !resting.has(day) && !busy.has(day),
  );
  return [...kept, ...empty.map(restOn)].sort(byDayAndOrder);
}
