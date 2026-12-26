import type { UserTransaction } from '../../db/user-scope.js';
import { hasDoneCardio, hasLifted } from '../../engine/week-planner/actuals.js';
import {
  canMoveItem,
  canSwapDays,
  moveItem,
  nextOrder,
  removeItem,
  swapDays,
  withRestDays,
} from '../../engine/week-planner/edits.js';
import { isFixed, isRest, type PlanItem } from '../../engine/week-planner/item.js';
import { ApiError } from '../../plugins/api-error.js';
import type { WeekFacts, WeekStore } from './week-facts.js';
import { isAccepted, proposedWeek } from './week-plan.js';
import type { WeekChange } from './week-planner.schemas.js';

/** Writing this week: the proposal taken, an item moved or removed, two days traded. */

/** The item under `id` of the week the change is about, or 404. */
function itemOf(week: readonly PlanItem[], id: string): PlanItem {
  const item = week.find((candidate) => candidate.id === id);
  if (item === undefined)
    throw new ApiError(404, 'item_not_found', 'The week has no such item any more');
  return item;
}

function checkedMove(week: readonly PlanItem[], id: string, to: string, today: string): PlanItem {
  const item = itemOf(week, id);
  if (!canMoveItem(item, to, today))
    throw new ApiError(
      400,
      'move_not_allowed',
      'An item moves to another day of this week, from today on',
    );
  return item;
}

/** An item of the lifter's own marked as skipped, as the app takes a week of a series out. */
const skipped = ({ document, ...item }: PlanItem): PlanItem => ({
  ...item,
  document: { ...document, activity: { ...(document['activity'] as object), skipped: true } },
});

/** The week after a change of its planned items. */
function changed(week: PlanItem[], change: WeekChange, today: string): PlanItem[] {
  switch (change.type) {
    case 'move':
      checkedMove(week, change.id, change.to, today);
      return moveItem(week, change.id, change.to, today);
    case 'swap':
      if (!canSwapDays(change.day, change.with, today))
        throw new ApiError(
          400,
          'swap_not_allowed',
          'Two days of this week trade, both from today on',
        );
      return swapDays(week, change.day, change.with, today);
    case 'remove': {
      const item = itemOf(week, change.id);
      if (isRest(item) && !isFixed(item))
        throw new ApiError(400, 'rest_day', 'A rest day goes when something is planned on it');
      return item.document['seriesId'] === undefined
        ? removeItem(week, change.id)
        : week.map((other) => (other === item ? skipped(item) : other));
    }
    case 'rest_days':
      return week;
  }
}

/** What a change of the week is made with. */
export interface WeekChangeContext {
  trx: UserTransaction;
  userId: string;
  facts: WeekFacts;
  store: WeekStore;
  newId: () => string;
}

/** The items from today on, those of the proposal as rows of their own; the lifter's keep their id. */
async function keep(
  { trx, userId, facts, store, newId }: WeekChangeContext,
  items: readonly PlanItem[],
  proposed: ReadonlySet<string> = new Set(),
): Promise<void> {
  const { today, days } = facts;
  const rows = items
    .filter(({ day }) => day >= today)
    .map((item) => (proposed.has(item.id) ? { ...item, id: newId() } : item));
  await store.replace(trx, userId, { from: today, to: days.at(-1) ?? today }, rows);
}

function proposedIds({ stored }: WeekFacts, week: readonly PlanItem[]): Set<string> {
  const known = new Set(stored.map(({ id }) => id));
  return new Set(week.map(({ id }) => id).filter((id) => !known.has(id)));
}

/** Keeps the proposal made from where the week stands now; an accepted week is planned again. */
export async function acceptProposal(context: WeekChangeContext): Promise<void> {
  const { facts } = context;
  const week = proposedWeek({ ...facts, stored: facts.stored.filter(isFixed) });
  await keep(context, week, proposedIds(facts, week));
}

/** A changed week from today on: a day left empty rests, one with something planned does not. */
function settled({ facts, newId }: WeekChangeContext, week: readonly PlanItem[]): PlanItem[] {
  const { today, actuals } = facts;
  const busy = new Set(
    actuals.filter((actual) => hasLifted(actual) || hasDoneCardio(actual)).map(({ day }) => day),
  );
  return withRestDays(week, today, busy, (day) => ({
    id: newId(),
    day,
    kind: 'rest',
    sort_order: 0,
    document: { reason: 'restDay' },
  }));
}

/**
 * Changes the week with its rest days set right; a changed proposal is accepted by it. Before the
 * planner is set up there is none: only what the lifter planned changes.
 */
async function edit(context: WeekChangeContext, change: WeekChange): Promise<void> {
  const { facts } = context;
  const { today, stored, setup } = facts;
  if (isAccepted(facts)) return keep(context, settled(context, changed(stored, change, today)));
  if (!setup.isSetUp) return keep(context, changed(stored, change, today));
  const week = proposedWeek(facts);
  const items = settled(context, changed(week, change, today));
  await keep(context, items, proposedIds(facts, week));
}

/** One item alone: the lifter's own while the week is not accepted, or one of a day gone by. */
async function changeAlone(
  { trx, userId, facts, store }: WeekChangeContext,
  item: PlanItem,
  change: Extract<WeekChange, { type: 'move' | 'remove' }>,
): Promise<void> {
  const { stored, today } = facts;
  if (change.type === 'move') {
    checkedMove(stored, item.id, change.to, today);
    const sort_order = nextOrder(stored, change.to);
    return store.save(trx, userId, { ...item, day: change.to, sort_order });
  }
  return item.document['seriesId'] === undefined
    ? store.remove(trx, userId, item.id)
    : store.save(trx, userId, skipped(item));
}

export async function changeWeek(context: WeekChangeContext, change: WeekChange): Promise<void> {
  const { facts } = context;
  const accepted = isAccepted(facts);
  if (change.type === 'rest_days') return accepted ? edit(context, change) : undefined;
  if (change.type === 'swap') return edit(context, change);
  const item = facts.stored.find(({ id }) => id === change.id);
  const isGone = change.type === 'remove' && item !== undefined && item.day < facts.today;
  return item !== undefined && (!accepted || isGone)
    ? changeAlone(context, item, change)
    : edit(context, change);
}
