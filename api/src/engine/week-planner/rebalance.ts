import { hasDoneBlock, hasLifted } from './actuals.js';
import { blockCap, sessionCap } from './distribute.js';
import {
  isAfterLifting,
  isFixed,
  isLegHeavy,
  isSkipped,
  minutesOf,
  plannedMinutesOf,
  withDocument,
  type PlanItem,
} from './item.js';
import { statusOf, type StatusContext } from './progress.js';

/** The week's cardio settings, as far as planning it again goes. */
export interface CardioTarget {
  /** Minutes of cardio the week is to reach. */
  minutes: number;
  /** The usual length of a session of its own. */
  sessionMinutes: number;
}

/**
 * An accepted week with its cardio planned again around what really happened (the app's
 * `cardio_rebalance.dart`): minutes a skipped, missed or shortened piece did not give go onto the
 * cardio the app planned from today on, sessions of their own first, each up to its cap. It only
 * changes what is shown; what still does not fit stays missing, and the totals show it.
 */
export function rebalanceCardio(
  week: readonly PlanItem[],
  target: CardioTarget,
  context: StatusContext,
): PlanItem[] {
  const { today, actuals } = context;
  const actualOf = (day: string) => actuals.find((actual) => actual.day === day);
  /** A block whose lifting was done without it. */
  const isGone = (item: PlanItem) =>
    isAfterLifting(item) && hasLifted(actualOf(item.day)) && !hasDoneBlock(actualOf(item.day));
  const isAhead = (item: PlanItem) =>
    item.kind === 'cardio' &&
    item.day >= today &&
    !isSkipped(item) &&
    statusOf(item, context) !== 'done' &&
    !isGone(item);
  const ahead = week.filter(isAhead);
  const done = actuals.reduce((sum, { cardioMinutes }) => sum + cardioMinutes, 0);
  let short = target.minutes - done - ahead.reduce((sum, item) => sum + plannedMinutesOf(item), 0);
  if (short <= 0) return [...week];
  const legDays = new Set(
    week.filter((item) => item.kind === 'strength' && isLegHeavy(item)).map(({ day }) => day),
  );
  const changed = new Map<string, PlanItem>();
  const grow = (item: PlanItem) => {
    const minutes = minutesOf(item) ?? 0;
    const cap = isAfterLifting(item)
      ? blockCap(legDays.has(item.day))
      : sessionCap(target.sessionMinutes);
    const more = Math.min(cap - minutes, short);
    if (more <= 0) return;
    changed.set(item.id, withDocument(item, { minutes: minutes + more }));
    short -= more;
  };
  const planned = ahead.filter((item) => !isFixed(item));
  for (const item of planned.filter((item) => !isAfterLifting(item))) grow(item);
  for (const item of planned.filter(isAfterLifting)) grow(item);
  return week.map((item) => changed.get(item.id) ?? item);
}
