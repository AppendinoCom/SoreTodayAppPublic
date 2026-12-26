import type { Exercise, LiveExercise, LiveSet } from '../api/types';
import type { PlannedSet, SlotDocument } from '../editor/model';
import { setTypeOf, slotSets } from '../editor/sets';
import { setsDoneBeforeSwap } from './swapSets';
import { isWarmup, samePlace } from './types';

/** An exercise swapped or planned otherwise, as it shows until the server lays the workout out. */

/** What a picked exercise is known by; both the library and the alternatives of a plan say it. */
export type PickedExercise = Pick<Exercise, 'id' | 'name' | 'equipment' | 'primary_muscles'>;

const isLogged = (line: LiveSet) => line.logged !== null;

const plannedOf = (slot: SlotDocument): PlannedSet[] => {
  const { warmups, working, intensity } = slotSets(slot);
  return [...warmups, ...working, ...intensity];
};

/** The sets a slot asks for, each with what `known` has at its place, then the ones beyond it. */
function linesFor(
  slot: SlotDocument,
  known: readonly LiveSet[],
  removed: LiveExercise['removed_sets'],
): LiveSet[] {
  const counts = new Map<string, number>();
  const planned = plannedOf(slot).flatMap((set): LiveSet[] => {
    const type = setTypeOf(set) as LiveSet['type'];
    const place = { type, set_index: counts.get(type) ?? 0 };
    counts.set(type, place.set_index + 1);
    if (removed[type]?.includes(place.set_index)) return [];
    const before = known.find((line) => samePlace(line, place));
    const { logged = null, previous = null } = before ?? {};
    // What to do in it follows from its plan: the server says that anew.
    const isKept = (before?.planned as PlannedSet | null | undefined)?.percent === set.percent;
    const suggested = isKept ? (before?.suggested ?? null) : previous;
    const done = { logged, previous, suggested, tip: null };
    return [{ ...place, extra: false, removable: true, planned: set, ...done }];
  });
  // What was logged stays, whatever is planned now.
  const beyond = known.filter(
    (line) => (isLogged(line) || line.extra) && !planned.some((other) => samePlace(other, line)),
  );
  const lines = [...planned, ...beyond.map((line) => ({ ...line, extra: true }))];
  const kinds = [...new Set([...planned, ...lines].map((line) => line.type))];
  const counted = lines.filter((line) => !isWarmup(line)).length;
  return kinds
    .flatMap((kind) => lines.filter((line) => line.type === kind))
    .map((line) => ({ ...line, removable: isWarmup(line) ? lines.length > 1 : counted > 1 }));
}

/** The exercise with its sets planned as `slot` says; what is logged stays. */
export function replanned(exercise: LiveExercise, slot: SlotDocument): LiveExercise {
  const lines = linesFor(slot, exercise.lines, exercise.removed_sets);
  // How a cardio session is led is for the server to say.
  return {
    ...{ ...exercise, slot: slot as LiveExercise['slot'], lines },
    ...{ guide: null, progression: null },
  };
}

/** Another exercise in the slot of `exercise`, nothing done of it yet. */
export function swappedExercise(
  exercise: LiveExercise,
  picked: PickedExercise,
  forGood: boolean,
): LiveExercise {
  const { slot, slot_id } = exercise;
  // The percentages planned count from the maximum of the new exercise.
  const planned = slot && { ...slot, exercise: picked.id };
  delete planned?.percentOf;
  return {
    ...exercise,
    key: `${slot_id ?? ''}/${picked.id}`,
    ...{ exercise_id: picked.id, name: picked.name, slot: forGood ? planned : slot },
    ...{ equipment: picked.equipment, primary_muscles: picked.primary_muscles },
    bodyweight: picked.equipment.includes('bodyweight'),
    ...{
      bar: null,
      best_weight: null,
      guide: null,
      progression: null,
      percent_load: null,
      notes: [],
      skipped: false,
      completed_at: null,
      extra_sets: {},
      removed_sets: {},
    },
    swapped: !forGood && slot?.exercise !== picked.id,
    lines: slot === null ? [] : linesFor(slot, [], {}),
  };
}

/** What was done of an exercise before another took its slot: its logged sets alone. */
const leftOf = (exercise: LiveExercise): LiveExercise[] => {
  const lines = exercise.lines
    .filter(isLogged)
    .map((line) => ({ ...line, extra: true, planned: null }));
  const left = {
    ...{ ...exercise, slot: null, guide: null, lines },
    ...{ swapped: false, removable: false, lasting: null },
  };
  return lines.length === 0 ? [] : [left];
};

const swapPartOf = (exercise: LiveExercise) => ({
  ...{ exerciseId: exercise.exercise_id, slotId: exercise.slot_id },
  removedSets: exercise.removed_sets,
  sets: exercise.lines.filter(isLogged).map((line) => ({ type: line.type, index: line.set_index })),
});

/**
 * `added` in the slot instead of what is done in it now, for the sets still to do; what was logged
 * before stands after it.
 */
export function swappedIn(
  exercises: readonly LiveExercise[],
  slotId: string,
  added: LiveExercise,
): LiveExercise[] {
  const known = exercises.find((each) => each.key === added.key)?.lines ?? [];
  const { slot } = added;
  const removed_sets =
    slot === null ? {} : setsDoneBeforeSwap(slot, exercises.map(swapPartOf), added.exercise_id);
  const taken =
    slot === null ? added : { ...added, removed_sets, lines: linesFor(slot, known, removed_sets) };
  return exercises.flatMap((each) => {
    if (each.slot_id !== slotId) return [each];
    if (each.slot !== null) return each.key === added.key ? [each] : [taken, ...leftOf(each)];
    return each.key === added.key ? [] : [each];
  });
}
