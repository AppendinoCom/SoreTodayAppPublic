import { isRecord, programDays, weekCount, type JsonRecord } from './program-day.js';

/**
 * What an edit of a program may not touch and what moves with its weeks (the app's `EditSession`
 * and `shiftSwaps`): a day or a week with a workout keeps its place, so the log stays with it, and
 * the lifter's swaps go where their week went.
 */

/** What of a program was trained. */
export interface TrainedPlan {
  /** The last week of the current cycle with a workout in it; 0 for none. */
  week: number;
  /** The days with a workout in any cycle. */
  dayIds: readonly string[];
}

/** For each week of the edited program, the number it had in the saved one; null for a new one. */
export type WeeksFrom = readonly (number | null)[];

/** The weeks of a program as they stand; one without weeks is one week repeated. */
export const weeksAsTheyAre = (program: JsonRecord): number[] =>
  Array.from({ length: weekCount(program) }, (_, index) => index + 1);

/** A trained day the edit takes out, or a trained week it takes out or moves; null for neither. */
export function trainedConflict(
  saved: JsonRecord,
  edited: JsonRecord,
  weeksFrom: WeeksFrom,
  trained: TrainedPlan,
): 'day' | 'week' | null {
  const ids = (program: JsonRecord) => new Set(programDays(program).map((day) => day['id']));
  const [before, after] = [ids(saved), ids(edited)];
  if (trained.dayIds.some((id) => before.has(id) && !after.has(id))) return 'day';
  const kept = Math.min(trained.week, weekCount(saved));
  const stays = weeksAsTheyAre(saved)
    .slice(0, kept)
    .every((week) => weeksFrom[week - 1] === week);
  return stays ? null : 'week';
}

/**
 * Where a swap that started in `week` starts now. One of a week taken out stays at its number,
 * right behind the weeks that were before it.
 */
export function weekNow(week: number, weeksFrom: WeeksFrom): number {
  const at = weeksFrom.indexOf(week);
  if (at >= 0) return at + 1;
  return weeksFrom.findLastIndex((from) => from !== null && from < week) + 2;
}

/** Whether the weeks are the same ones in the same places. */
export const sameWeeks = (saved: JsonRecord, weeksFrom: WeeksFrom): boolean =>
  weeksFrom.length === weekCount(saved) && weeksFrom.every((from, index) => from === index + 1);

/** The slots of every day of a program. */
export const slotIdsOf = (program: JsonRecord): Set<unknown> =>
  new Set(
    programDays(program).flatMap((day) =>
      Array.isArray(day['slots']) ? day['slots'].filter(isRecord).map((slot) => slot['id']) : [],
    ),
  );
