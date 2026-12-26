import type { JsonRecord, SlotChangeRef } from '../plan/program-day.js';
import { sameJson } from '../plan/slot-sets.js';
import { dayStates } from './day-weeks.js';
import {
  EXERCISE_FIELDS,
  exercisesIn,
  type ExerciseField,
  type FormerExercises,
  type FormerIds,
  type UpdateExercise,
} from './former-exercises.js';
import { plannedDay, weeksIn, type Plan } from './plan.js';

type Known = ReadonlyMap<string, UpdateExercise>;

/** An exercise the lifter has, as it is and as a newer program has it. */
export interface ExerciseRefresh {
  from: UpdateExercise;
  to: UpdateExercise;
}

/** What an exercise is called, and what it is called after an update. */
export interface ExerciseRename {
  from: string;
  to: string;
}

/** A program the lifter has besides the one that is updated. */
export interface OtherProgram {
  plan: Plan;
  swaps: readonly SlotChangeRef[];
}

/** The exercises whose own note or substitutions a slot of the programs shows, having none itself. */
function readByOthers(others: readonly OtherProgram[]): Record<'note' | 'subs', Set<unknown>> {
  const read = { note: new Set<unknown>(), subs: new Set<unknown>() };
  const see = (exercise: unknown, says: JsonRecord): void => {
    if (says['note'] === undefined || says['note'] === null) read.note.add(exercise);
    if (says['subs'] === undefined || says['subs'] === null) read.subs.add(exercise);
  };
  for (const { plan, swaps } of others) {
    for (const day of plan.days)
      for (const week of weeksIn(plan))
        for (const slot of plannedDay(plan, week, day.id)!.slots) see(slot.exercise, slot);
    for (const { patch } of swaps)
      if (typeof patch?.['exercise'] === 'string') see(patch['exercise'], patch);
  }
  return read;
}

/**
 * What a newer version of a program changes about the exercises the lifter already has (the app's
 * `refreshedExercises`).
 *
 * Of what the new version says about one, only that takes the place of a stored value which an
 * earlier version brought and nobody changed since: a video the lifter set stays, and so do their
 * own exercises. A note and the substitutions also stay where one of the other programs reads
 * them: it would say something else from now on, though it was not updated. What an exercise needs
 * is taken over where nobody knows it.
 */
export function refreshedExercises(
  latest: Plan,
  known: Known,
  former: FormerExercises,
  others: readonly OtherProgram[],
): ExerciseRefresh[] {
  const read = readByOthers(others);
  const isRead = (field: ExerciseField, id: string) =>
    (field === 'note' || field === 'subs') && read[field].has(id);
  return exercisesIn(latest).flatMap((fresh) => {
    const stored = known.get(fresh.id);
    if (stored?.source !== 'program') return [];
    const fields = EXERCISE_FIELDS.filter(
      (field) =>
        former.hasSaid(stored.id, field, stored[field]) &&
        !sameJson(stored[field], fresh[field]) &&
        !isRead(field, stored.id),
    );
    const lacksEquipment = stored.equipment.length === 0 && fresh.equipment.length > 0;
    if (fields.length === 0 && !lacksEquipment) return [];
    const taken = Object.fromEntries(fields.map((field) => [field, fresh[field]]));
    const equipment = lacksEquipment ? fresh.equipment : stored.equipment;
    return [{ from: stored, to: { ...stored, ...taken, equipment } }];
  });
}

/**
 * The videos the lifter set on an exercise under a former id, by its id of today; null where they
 * took it away. One they chose under today's id, too, stays.
 */
export function videosSetBefore(
  ids: FormerIds,
  latest: Plan,
  known: Known,
  former: FormerExercises,
): Map<string, string | null> {
  const fresh = new Map(exercisesIn(latest).map(({ id, video }) => [id, video]));
  const isChosen = (id: string): boolean => {
    const stored = known.get(id);
    return (
      stored !== undefined &&
      stored.video !== (fresh.get(ids.get(id) ?? id) ?? null) &&
      !former.hasSaid(id, 'video', stored.video)
    );
  };
  return new Map(
    [...ids]
      .filter(([before, now]) => isChosen(before) && !isChosen(now))
      .map(([before, now]) => [now, known.get(before)!.video]),
  );
}

const letters = (name: string): string => name.toLowerCase().replaceAll(/[^a-z0-9]+/g, '');

/** Another name; `EZ Bar Curl` and `EZ-Bar Curl` are one. */
const isOtherName = (a: string, b: string): boolean => letters(a) !== letters(b);

/**
 * The exercises of the stored plan that go by another name after an update: those that get one,
 * and those under a former id, which become the exercise of today.
 */
export function exerciseRenames(
  stored: Plan,
  ids: FormerIds,
  refreshes: readonly ExerciseRefresh[],
  known: { before: Known; after: Known },
): ExerciseRename[] {
  const planned = new Set(
    stored.days.flatMap(({ id }) =>
      [...dayStates(stored, id).values()].flatMap(({ slots }) =>
        [...slots.values()].map(({ exercise }) => exercise),
      ),
    ),
  );
  const joined = [...ids].flatMap(([before, now]) => {
    const [from, to] = [known.before.get(before)?.name, known.after.get(now)?.name];
    return planned.has(before) && from !== undefined && to !== undefined ? [{ from, to }] : [];
  });
  const renames = [
    ...refreshes.map(({ from, to }) => ({ from: from.name, to: to.name })),
    ...joined,
  ]
    .filter(({ from, to }) => isOtherName(from, to))
    .map(({ from, to }) => ({ from: from.trim(), to: to.trim() }));
  return renames.filter(
    (rename, index) => renames.findIndex((each) => sameJson(each, rename)) === index,
  );
}
