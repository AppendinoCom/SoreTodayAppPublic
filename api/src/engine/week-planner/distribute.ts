import { STANDALONE_RANGE, AFTER_LIFTING_RANGE } from '../cardio/prefs.js';
import { BROKEN, CLASH, type WeekBoard } from './board.js';
import { isHardNeed, type CardioBudget, type CardioNeed } from './cardio-budget.js';
import { isSkipped, plannedMinutesOf, type PlanItem } from './item.js';

/** Hands out what the week's cardio still needs (the app's `cardio_distribution.dart`). */

/** No session of its own shorter than this. */
const MIN_STANDALONE = 20;
/** A session takes over minutes of the rest of the week up to this share of its usual length. */
const STRETCH = 1.5;
/** No block after lifting shorter than this. */
export const MIN_BLOCK = 8;
/** A block after a leg-heavy session stays this short at most. */
const LEG_DAY_BLOCK = 15;

export interface CardioPlacement {
  /** The day's index on the board. */
  day: number;
  need: CardioNeed;
}

/** The most minutes a session of its own, or a block, may grow to. */
export const sessionCap = (usual: number): number =>
  Math.min(STANDALONE_RANGE.max, Math.round(usual * STRETCH));
export const blockCap = (isLegDay: boolean): number =>
  isLegDay ? LEG_DAY_BLOCK : AFTER_LIFTING_RANGE.max;

/** Minutes of the lifter's own cardio from today to Sunday: what is not planned again. */
const ownMinutes = (board: WeekBoard, fixed: readonly PlanItem[]): number =>
  fixed
    .filter(
      (item) =>
        item.kind === 'cardio' && !isSkipped(item) && board.days.indexOf(item.day) >= board.today,
    )
    .reduce((sum, item) => sum + plannedMinutesOf(item), 0);

/** `left` minutes as sessions of `length`: a short rest is spread over the others. */
function lengthsOf(left: number, length: number): number[] {
  const count = Math.floor(left / length);
  const rest = left % length;
  if (count === 0) return [left];
  const full = Array.from({ length: count }, () => length);
  if (rest >= MIN_STANDALONE) return [...full, rest];
  return full.map((minutes, i) => minutes + Math.floor(rest / count) + (i < rest % count ? 1 : 0));
}

/** The cheapest day for a session of its own: never a lifting day, nor one costing `allowed`. */
function bestDay(board: WeekBoard, need: CardioNeed, allowed: number): number | null {
  let best: number | null = null;
  let bestScore = allowed;
  for (const day of board.open) {
    if (board.strengthAt(day) !== null) continue;
    const score = board.cardioPenalty(need, day);
    if (score < bestScore) {
      best = day;
      bestScore = score;
    }
  }
  return best;
}

/** A block on each lifting day still to come without other cardio. */
function blocksOf(board: WeekBoard, block: CardioNeed, minutesLeft: number): CardioPlacement[] {
  const isDoneToday = (day: number) =>
    day === board.today && (board.hasLiftedToday || board.hasCardioToday);
  const days = board.open.filter(
    (day) =>
      board.strengthAt(day) !== null &&
      board.cardioAt(day) === 0 &&
      board.reserved[day] !== true &&
      !isDoneToday(day),
  );
  const blocks: CardioPlacement[] = [];
  let left = minutesLeft;
  for (const day of days) {
    if (left < MIN_BLOCK) break;
    const most = board.legsAt(day) ? Math.min(block.minutes, LEG_DAY_BLOCK) : block.minutes;
    const minutes = Math.min(most, left);
    blocks.push({ day, need: { ...block, minutes } });
    left -= minutes;
  }
  return blocks;
}

/** Sessions of their own, hard ones first; a hard one no day allows is planned easy instead. */
function sessionsOf(
  board: WeekBoard,
  { hard, hardCount }: CardioBudget,
  easy: CardioNeed,
  minutesLeft: number,
): CardioPlacement[] {
  const placed: CardioPlacement[] = [];
  for (const [k, minutes] of lengthsOf(minutesLeft, easy.minutes).entries()) {
    const wanted =
      hard !== null && k < hardCount ? { ...hard, minutes: Math.min(minutes, hard.minutes) } : null;
    const hardDay = wanted === null ? null : bestDay(board, wanted, CLASH);
    const need = wanted !== null && hardDay !== null ? wanted : { ...easy, minutes };
    const day = hardDay ?? bestDay(board, need, BROKEN);
    if (day === null) continue;
    board.addCardio(day, 1, isHardNeed(need));
    placed.push({ day, need });
  }
  return placed;
}

const total = (placed: readonly CardioPlacement[]): number =>
  placed.reduce((sum, { need }) => sum + need.minutes, 0);

/** Puts `minutesLeft` onto the sessions first, then onto the blocks, each up to its cap. */
function folded(
  board: WeekBoard,
  usual: number | null,
  blocks: readonly CardioPlacement[],
  sessions: readonly CardioPlacement[],
  minutesLeft: number,
): CardioPlacement[] {
  let left = minutesLeft;
  const grown = ({ day, need }: CardioPlacement): CardioPlacement => {
    const cap = need.afterLifting ? blockCap(board.legsAt(day)) : sessionCap(usual ?? need.minutes);
    const more = Math.max(0, Math.min(cap - need.minutes, left));
    left -= more;
    return { day, need: { ...need, minutes: need.minutes + more } };
  };
  const first = sessions.map(grown);
  return [...blocks.map(grown), ...first];
}

/**
 * The lifter's own cardio counts first; then a block after lifting on each lifting day; the rest
 * as sessions of their own on days without lifting. Minutes no day can take go onto what is
 * planned; what still does not fit is left out, and the week's totals show it.
 */
export function distributeCardio(
  board: WeekBoard,
  budget: CardioBudget,
  fixed: readonly PlanItem[],
): CardioPlacement[] {
  const { afterLifting, easy } = budget;
  const left = budget.minutesLeft - ownMinutes(board, fixed);
  if (left <= 0) return [];
  const blocks = afterLifting === null ? [] : blocksOf(board, afterLifting, left);
  const afterBlocks = left - total(blocks);
  const sessions =
    easy === null || afterBlocks < MIN_STANDALONE
      ? []
      : sessionsOf(board, budget, easy, afterBlocks);
  const rest = afterBlocks - total(sessions);
  return folded(board, easy?.minutes ?? null, blocks, sessions, Math.max(0, rest));
}
