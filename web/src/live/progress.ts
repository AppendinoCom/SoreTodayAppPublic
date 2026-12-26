import type { LiveExercise, LiveSet, LiveWorkout } from '../api/types';
import { isSession } from './cardio/session';
import { countedLines, isClosed } from './types';
import { t } from '../text/text';

/**
 * How far a workout in progress is, as the app counts it (`sheet_progress.dart`): lifting by its
 * sets, a cardio session of parts by its blocks, never as sets.
 */

/** A session started freely is one part, which the app counts as a set. */
const hasBlocks = (exercise: LiveExercise): boolean =>
  isSession(exercise) && (exercise.guide?.parts.length ?? 0) > 1;

const isLogged = ({ logged }: LiveSet): boolean => logged !== null;

/** What an exercise says it has of: every part of a session, its warm-up too, or its sets. */
export const askedLines = (exercise: LiveExercise): LiveSet[] =>
  isSession(exercise) ? exercise.lines : countedLines(exercise);

/** Sets logged of those asked for; a closed exercise asks for no more than was done. */
export function progressOf(exercises: readonly LiveExercise[]): { done: number; total: number } {
  let done = 0;
  let total = 0;
  for (const exercise of exercises) {
    if (hasBlocks(exercise)) continue;
    const counted = countedLines(exercise);
    const logged = counted.filter(isLogged).length;
    done += logged;
    total += isClosed(exercise) ? logged : counted.length;
  }
  return { done, total };
}

/** The blocks of the cardio sessions with every part logged; null without a session. */
export function blocksOf(
  exercises: readonly LiveExercise[],
): { done: number; total: number } | null {
  const sessions = exercises.filter(hasBlocks);
  if (sessions.length === 0) return null;
  let done = 0;
  let total = 0;
  for (const { guide, lines } of sessions) {
    const planned = lines.filter((line) => !line.extra);
    const places = guide?.parts.map((part) => part.block.at) ?? [];
    const open = new Set(places.filter((_, at) => planned[at]?.logged === null));
    const blocks = new Set(places).size;
    done += blocks - open.size;
    total += blocks;
  }
  return { done, total };
}

/** `2 of 5 sets · 1 of 4 blocks`; empty before anything is asked for. */
export function progressText(workout: LiveWorkout): string {
  const { done_sets: done, total_sets: total, exercises } = workout;
  const blocks = blocksOf(exercises);
  return [
    total > 0 && t('{done} of {total} sets', { done, total }),
    blocks && t('{done} of {total} blocks', { done: blocks.done, total: blocks.total }),
  ]
    .filter(Boolean)
    .join(' · ');
}

/** `2 of 5` where there is little room: the sets, or the blocks of a workout without any. */
export function shortProgressText(workout: LiveWorkout): string {
  const { done_sets: done, total_sets: total, exercises } = workout;
  const counted = total > 0 ? { done, total } : blocksOf(exercises);
  return counted ? t('{done} of {total}', { done: counted.done, total: counted.total }) : '';
}

/** Something was done and nothing asked for is left. */
export function isAllDone({ done_sets: done, total_sets: total, exercises }: LiveWorkout): boolean {
  const sessions = exercises.filter(hasBlocks);
  const isOver = (session: LiveExercise) => isClosed(session) || session.lines.every(isLogged);
  const any = done > 0 || sessions.some(({ lines }) => lines.some(isLogged));
  return any && done >= total && sessions.every(isOver);
}
