import type { ProgramDocument, RoutineDocument } from './model';
import { weekKindOf } from './program';
import { resolveProgramDay, weekCountOf, weekOf } from './programResolve';
import { setTypeOf } from './sets';

/** From this target RIR on a set is light (the app's `deloadRir`). */
const LIGHT_RIR = 3;

/** The highest target RIR of the working sets of each exercise of a day. */
const effortOf = (day: RoutineDocument): Map<string, number> =>
  new Map(
    (day.slots ?? []).flatMap(({ id, sets = [] }) => {
      const rirs = sets.flatMap((set) =>
        setTypeOf(set) === 'working' && typeof set.rir === 'number' ? [set.rir] : [],
      );
      return rirs.length > 0 ? [[id, Math.max(...rirs)] as const] : [];
    }),
  );

/**
 * Whether a week reads as a deload although nobody said what it is for: an exercise of it is light
 * and lighter than the week before (the app's `looksLikeDeload`). Only a hint to mark it.
 */
export function looksLikeDeload(program: ProgramDocument, weekNumber: number): boolean {
  if (weekNumber < 2 || weekNumber > weekCountOf(program)) return false;
  const week = weekOf(program, weekNumber);
  if (week.kind !== undefined || weekKindOf(week) !== 'normal') return false;
  return program.days.some(({ id }) => {
    const before = effortOf(resolveProgramDay(program, weekNumber - 1, id));
    return [...effortOf(resolveProgramDay(program, weekNumber, id))].some(
      ([slot, rir]) => rir >= LIGHT_RIR && rir > (before.get(slot) ?? Infinity),
    );
  });
}
