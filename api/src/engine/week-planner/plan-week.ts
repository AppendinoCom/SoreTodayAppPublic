import type { WeekKind } from '../plan/week-kind.js';
import { WeekBoard, type BoardInput } from './board.js';
import type { CardioBudget, CardioNeed } from './cardio-budget.js';
import { distributeCardio } from './distribute.js';
import { byDayAndOrder, type Focus, type PlanItem, type PlanReason } from './item.js';
import type { StrengthLoad } from './strength-load.js';

/** Plans the rest of a week (the app's `week_planner.dart`). */

/** Where a planned strength session comes from. */
export interface StrengthPlan {
  source: 'program' | 'routine' | 'smart';
  programId?: string;
  weekNumber?: number;
  dayId?: string;
  routineId?: string;
  focus?: Focus;
  easyWeek?: Exclude<WeekKind, 'normal'>;
  legHeavy?: true;
}

/** A strength session the week should have, on a fixed weekday or wherever it fits best. */
export interface StrengthCandidate {
  plan: StrengthPlan;
  load: StrengthLoad;
  minutes: number;
  reason: PlanReason;
  title: string | null;
  /** 1 is Monday; null lets the planner choose. */
  weekday: number | null;
}

export interface WeekPlannerInput extends BoardInput {
  /** The strength sessions still to do this week, in the order they are to be done. */
  strength: readonly StrengthCandidate[];
  cardio: CardioBudget;
}

/** Every choice of `count` of `items`, in order, earliest first. */
function* choices(items: readonly number[], count: number, from = 0): Generator<number[]> {
  if (count === 0) {
    yield [];
    return;
  }
  for (let i = from; i <= items.length - count; i++)
    for (const rest of choices(items, count - 1, i + 1)) yield [items[i] as number, ...rest];
}

/**
 * The days for lifting without a day of its own, in order, out of `open`: the cheapest choice, the
 * earliest of equals, with enough days left empty for the rest days.
 */
function bestDays(
  board: WeekBoard,
  open: readonly number[],
  flexible: readonly StrengthCandidate[],
): number[] {
  const emptyOpen = open.filter((day) => board.isEmpty(day)).length;
  const keep = Math.max(0, board.minRestDays - (board.restDays - emptyOpen));
  const count = Math.min(flexible.length, open.length - keep);
  if (count <= 0) return [];
  let best: number[] = [];
  let bestScore = Infinity;
  for (const days of choices(open, count)) {
    for (const [k, day] of days.entries()) board.strength[day] = flexible[k]?.load ?? null;
    const score = board.strengthPenalty();
    for (const day of days) board.strength[day] = null;
    if (score < bestScore) {
      best = days;
      bestScore = score;
    }
  }
  return best;
}

type Placed = Map<number, StrengthCandidate>;

/** Lifting on its own weekday first, the rest where it costs least. */
function placeStrength(board: WeekBoard, candidates: readonly StrengthCandidate[]): Placed {
  const placed: Placed = new Map();
  const open = new Set(board.openForStrength);
  const put = (day: number, candidate: StrengthCandidate) => {
    board.strength[day] = candidate.load;
    placed.set(day, candidate);
    open.delete(day);
  };
  for (const candidate of candidates) {
    const day = (candidate.weekday ?? 0) - 1;
    if (candidate.weekday !== null && open.has(day)) put(day, candidate);
  }
  const flexible = candidates.filter(({ weekday }) => weekday === null);
  const days = bestDays(
    board,
    [...open].sort((a, b) => a - b),
    flexible,
  );
  for (const [k, day] of days.entries()) {
    const candidate = flexible[k];
    if (candidate !== undefined) put(day, candidate);
  }
  return placed;
}

const itemAt = (
  day: string,
  sort_order: number,
  kind: PlanItem['kind'],
  document: PlanItem['document'],
): PlanItem => ({ id: `plan-${day}-${String(sort_order)}`, day, kind, sort_order, document });

function strengthItem(day: string, order: number, candidate: StrengthCandidate): PlanItem {
  const { title, minutes, plan, reason } = candidate;
  return itemAt(day, order, 'strength', {
    ...(title === null ? {} : { title }),
    minutes,
    reason: plan.easyWeek === undefined ? reason : 'easyWeek',
    strength: plan,
  });
}

function cardioItem(day: string, order: number, need: CardioNeed, withLifting: boolean): PlanItem {
  const { type, minutes, reason, zone, afterLifting } = need;
  // At the gym to lift anyway: its machine rather than outside.
  const modality = (withLifting ? need.inGym : null) ?? need.modality;
  return itemAt(day, order, 'cardio', {
    minutes,
    reason,
    cardio: { type, modality, zone, ...(afterLifting ? { afterLifting: true } : {}) },
  });
}

/** Why an empty day rests: after a hard day, before one, or just to rest. */
function restReason(board: WeekBoard, day: number): PlanReason {
  const wasHard = (i: number) =>
    board.hardCardioAt(i) || (board.strengthAt(i)?.regions.size ?? 0) > 0;
  if (wasHard(day - 1)) return 'restAfterHard';
  return wasHard(day + 1) ? 'restBeforeHard' : 'restDay';
}

function itemsOn(
  board: WeekBoard,
  day: number,
  lifting: StrengthCandidate | undefined,
  cardio: readonly CardioNeed[],
): PlanItem[] {
  const iso = board.days[day] ?? '';
  const first = board.fixedOrder[day] ?? 0;
  if (lifting === undefined && cardio.length === 0) {
    const isDone = day === board.today && !board.isEmpty(day);
    return isDone || first > 0 ? [] : [itemAt(iso, 0, 'rest', { reason: restReason(board, day) })];
  }
  const hasLifting = lifting !== undefined;
  return [
    ...(hasLifting ? [strengthItem(iso, first, lifting)] : []),
    ...cardio.map((need, k) => cardioItem(iso, first + (hasLifting ? 1 : 0) + k, need, hasLifting)),
  ];
}

/**
 * The rest of the week, from today to Sunday: lifting, cardio and rest days, each with why it is
 * where it is. The same input gives the same week. The lifter's own items are on the board before
 * all that and come out as they went in. What does not fit is left out.
 */
export function planWeek(input: WeekPlannerInput): PlanItem[] {
  const board = new WeekBoard(input);
  const strength = placeStrength(board, input.strength);
  const cardio = distributeCardio(board, input.cardio, input.fixed);
  const own = input.fixed.filter(({ day }) => day >= input.today && board.days.includes(day));
  return [
    ...board.open.flatMap((day) =>
      itemsOn(
        board,
        day,
        strength.get(day),
        cardio.filter((placed) => placed.day === day).map(({ need }) => need),
      ),
    ),
    ...own,
  ].sort(byDayAndOrder);
}
