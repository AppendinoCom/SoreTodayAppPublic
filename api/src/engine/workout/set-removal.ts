import { plannedSetsOf } from '../plan/planned-sets.js';
import { countedLines, isWarmup, type SheetExercise } from './sheet-types.js';

/**
 * Whether a set may be taken out of the workout (the app's `canRemoveLine`). The last set that
 * counts stays: the exercise itself can be skipped or removed instead.
 */
export const canRemoveLine = (sheet: SheetExercise, line: { type: string }): boolean =>
  isWarmup(line) ? sheet.lines.length > 1 : countedLines(sheet).length > 1;

export interface SetRemoval {
  /** Sets cut from the end of the kind: added ones, or sets of a plan that is the workout's own. */
  dropped: number;
  /** Indexes taken out but kept in place, so the sets after them keep their targets; sorted. */
  removed: number[];
}

/**
 * Takes the set at `index` out of `count` sets of one kind, `removed` of them already out. A set
 * at the end (from `floor` on) goes for good, and with it any already taken out that it leaves at
 * the end; one in between is only marked.
 */
export function removeSetAt({
  index,
  count,
  floor,
  removed,
}: {
  index: number;
  count: number;
  floor: number;
  removed: readonly number[];
}): SetRemoval {
  const out = new Set([...removed, index]);
  let end = count;
  while (end > floor && out.has(end - 1)) {
    out.delete(end - 1);
    end -= 1;
  }
  return { dropped: count - end, removed: [...out].sort((a, b) => a - b) };
}

/** The index places the sets of a kind take, the ones taken out included. */
export function setPlacesOf(sheet: SheetExercise, type: string): number {
  const shown = sheet.lines.filter((line) => line.type === type).map((line) => line.index + 1);
  const out = (sheet.removedSets[type] ?? []).map((index) => index + 1);
  return Math.max(0, ...shown, ...out);
}

/** How many sets of a kind the plan has. */
export const plannedCountOf = (sheet: SheetExercise, type: string): number =>
  sheet.slot === null ? 0 : plannedSetsOf(sheet.slot).filter((set) => set.type === type).length;
