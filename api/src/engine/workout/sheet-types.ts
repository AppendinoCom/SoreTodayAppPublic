import { guideOf } from '../cardio/guide.js';
import type { PlannedSet } from '../plan/planned-sets.js';
import type { JsonRecord } from '../plan/program-day.js';

/** A set as it was logged, whatever else its row holds. */
export interface DoneSet {
  type: string;
  /** Place among the sets of its type of the exercise, from 0. */
  index: number;
  weight: number | null;
  weightText: string | null;
  reps: number | null;
  seconds: number | null;
  meters: number | null;
  rir: number | null;
  loggedAt: string;
  modifiedAt: string | null;
}

/** An exercise row of a workout with its sets. */
export interface DoneExercise<S extends DoneSet = DoneSet> {
  exerciseId: string;
  slotId: string | null;
  skipped: boolean;
  completedAt: string | null;
  extraSets: Readonly<Record<string, number>> | null;
  removedSets: Readonly<Record<string, readonly number[]>> | null;
  sets: readonly S[];
}

/** One set of a workout as the lifter sees it: what is asked for and what was logged. */
export interface SheetLine<S extends DoneSet = DoneSet> {
  type: string;
  index: number;
  /** A set beyond the plan carries the plan of the last planned set of its kind. */
  planned: PlannedSet | null;
  logged: S | null;
  /** On top of the plan: added by the lifter, or logged beyond it. */
  extra: boolean;
}

/** One exercise of a workout with its sets lined up (the app's `ExerciseSheet`). */
export interface SheetExercise<S extends DoneSet = DoneSet> {
  /** The exercise done, which may stand in for the slot's own. */
  exerciseId: string;
  /** The slot of the plan it is done for; null outside the plan. */
  slot: JsonRecord | null;
  /** The slot its sets are logged under; also set for what was done before a swap. */
  slotId: string | null;
  skipped: boolean;
  completedAt: string | null;
  /** Done in place of the slot's exercise in this workout. */
  swapped: boolean;
  extraSets: Readonly<Record<string, number>>;
  removedSets: Readonly<Record<string, readonly number[]>>;
  lines: SheetLine<S>[];
}

/** Tells the exercises of a workout apart (the app's `ExerciseSheet.key`). */
export const sheetKey = (sheet: Pick<SheetExercise, 'slotId' | 'exerciseId'>): string =>
  `${sheet.slotId ?? ''}/${sheet.exerciseId}`;

export const slotIdOf = (slot: JsonRecord): string => String(slot['id']);

export const isWarmup = (line: { type: string }): boolean => line.type === 'warmup';

/** The sets that count: everything but warm-ups. */
export const countedLines = <S extends DoneSet>(sheet: SheetExercise<S>): SheetLine<S>[] =>
  sheet.lines.filter((line) => !isWarmup(line));

/** Every counted set is logged; an exercise with nothing to count is never complete by itself. */
export function isComplete(sheet: SheetExercise): boolean {
  const counted = countedLines(sheet);
  return counted.length > 0 && counted.every((line) => line.logged !== null);
}

/** The lifter closed the exercise before its sets were all logged. */
export const isClosed = (sheet: SheetExercise): boolean =>
  sheet.skipped || sheet.completedAt !== null;

/** A cardio session of parts is counted by its blocks, never as sets (the app's `WorkoutProgress`). */
const isCountedByBlocks = ({ lines }: SheetExercise): boolean => {
  const guide = guideOf(lines.filter((line) => !line.extra).map((line) => line.planned));
  return guide !== null && guide.parts.length > 1;
};

/** How many counted sets are logged and asked for; a closed exercise asks for no more than was done. */
export function sheetProgress(sheets: readonly SheetExercise[]): { done: number; total: number } {
  let done = 0;
  let total = 0;
  for (const sheet of sheets) {
    if (isCountedByBlocks(sheet)) continue;
    const counted = countedLines(sheet);
    const logged = counted.filter((line) => line.logged !== null).length;
    done += logged;
    total += isClosed(sheet) ? logged : counted.length;
  }
  return { done, total };
}
