import type { UpdateExercise } from './former-exercises.js';
import { trainedDay, weeksIn, type Plan, type RunPlan } from './plan.js';

/** An exercise of the lifter's plan the new version does not have. */
export interface OwnExercise {
  slotId: string;
  name: string;
  dayName: string;
  /** The weeks from 1 it is trained in, in order. */
  weeks: number[];
}

/**
 * The exercises of the run on the days of the new version that it does not have there, in the
 * order of the plan. Days of the lifter's own are no part of the update, nor are the dropped
 * slots, which are the program's.
 */
export function exercisesNotIn(
  latest: Plan,
  run: RunPlan,
  known: ReadonlyMap<string, UpdateExercise>,
  dropped: ReadonlySet<string>,
): OwnExercise[] {
  const own = new Map<string, OwnExercise>();
  for (const day of latest.days) {
    const inNew = new Set(day.slots.map(({ id }) => id));
    for (const week of weeksIn(run.plan)) {
      const trained = trainedDay(run, week, day.id);
      for (const { id: slotId, exercise } of trained?.slots ?? []) {
        if (inNew.has(slotId) || dropped.has(slotId)) continue;
        own.set(slotId, {
          slotId,
          name: known.get(exercise)?.name.trim() ?? exercise,
          dayName: trained!.name,
          weeks: [...(own.get(slotId)?.weeks ?? []), week],
        });
      }
    }
  }
  return [...own.values()];
}

/**
 * The slots of the run that the new version takes out: those of `shipped`, which an earlier
 * version had, while they train what `base`, the version the plan was brought in as, has in them.
 * One with another exercise in it is the lifter's.
 */
export function droppedSlots(
  latest: Plan,
  run: RunPlan,
  base: Plan,
  shipped: ReadonlySet<string>,
): ReadonlySet<string> {
  const inNew = new Set(latest.days.flatMap(({ slots }) => slots.map(({ id }) => id)));
  const gone = new Set([...shipped].filter((id) => !inNew.has(id)));
  const old: RunPlan = { plan: base, swaps: [], cycle: 1 };
  for (const day of run.plan.days) {
    if (!day.slots.some(({ id }) => gone.has(id))) continue;
    for (const week of weeksIn(run.plan)) {
      const before = week <= weeksIn(base).length ? trainedDay(old, week, day.id) : null;
      const planned = new Map(before?.slots.map(({ id, exercise }) => [id, exercise]));
      for (const { id, exercise } of trainedDay(run, week, day.id)!.slots)
        if (planned.has(id) && planned.get(id) !== exercise) gone.delete(id);
    }
  }
  return gone;
}
