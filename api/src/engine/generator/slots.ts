import { isCompoundFamily, movementOf } from '../library/movement.js';
import { estimateSlotSeconds } from '../plan/day-estimate.js';
import { plannedSetsOf, type PlannedSet } from '../plan/planned-sets.js';
import type { JsonRecord } from '../plan/program-day.js';
import { withSets } from '../plan/slot-sets.js';
import type { LiftCatalogue, LiftExercise } from './lift-exercise.js';
import { warmupSets, workingSetFor, type GoalPrescription } from './prescription.js';

/** Edits of the slots of a workout being put together (the app's `slot_edits.dart`). */

/** A slot in the form a plan keeps it. */
export type Slot = JsonRecord & { id: string; exercise: string };

const isWarmup = (set: PlannedSet): boolean => set.type === 'warmup';

/** The working sets of a slot, warm-ups left out. */
export const workingCount = (slot: Slot): number =>
  plannedSetsOf(slot).filter((set) => !isWarmup(set)).length;

const withPlanned = (slot: Slot, sets: readonly PlannedSet[]): Slot => withSets(slot, sets) as Slot;

export interface SlotShape {
  warmups: number;
  working: number;
  withRir: boolean;
}

/** A slot of an exercise: its warm-ups, then the working sets its prescription asks for. */
export function newSlot(
  id: string,
  exercise: LiftExercise,
  prescription: GoalPrescription,
  { warmups, working, withRir }: SlotShape,
): Slot {
  const set = workingSetFor(exercise, prescription, withRir);
  return withPlanned({ id, exercise: exercise.id }, [
    ...warmupSets(warmups),
    ...Array.from({ length: working }, () => set),
  ]);
}

/** A slot given an exercise: the percentages of another one count from its own maximum. */
export function ofExercise<S extends JsonRecord>(slot: S, exerciseId: string): S {
  const { percentOf, ...rest } = slot;
  const isSame = slot['exercise'] === exerciseId && percentOf !== undefined;
  return { ...rest, ...(isSame && { percentOf }), exercise: exerciseId } as unknown as S;
}

/** The slot for another exercise: as many working sets, prescribed for it; warm-ups for a big lift. */
export function withExercise(
  slot: Slot,
  exercise: LiftExercise,
  prescription: GoalPrescription,
  withRir: boolean,
): Slot {
  const sets = plannedSetsOf(slot);
  const warmups = sets.filter(isWarmup).length;
  const fresh = newSlot(slot.id, exercise, prescription, {
    warmups: isCompoundFamily(movementOf(exercise)) ? warmups : 0,
    working: sets.length - warmups,
    withRir,
  });
  return withPlanned(ofExercise(slot, exercise.id), plannedSetsOf(fresh));
}

/** The slot with so many working sets: the last one repeated, or the last ones taken away. */
export function withWorkingCount(slot: Slot, count: number): Slot {
  const sets = plannedSetsOf(slot);
  const working = sets.filter((set) => !isWarmup(set));
  const last = working.at(-1);
  if (last === undefined) return slot;
  return withPlanned(slot, [
    ...sets.filter(isWarmup),
    ...Array.from({ length: count }, (_, index) => working[index] ?? last),
  ]);
}

const groupOf = (slot: Slot | undefined): unknown => slot?.['superset'];

/** A slot without some of its fields. */
export const withoutFields = (slot: Slot, ...fields: readonly string[]): Slot =>
  Object.fromEntries(Object.entries(slot).filter(([key]) => !fields.includes(key))) as Slot;

/** Every superset without two neighbours left in it taken apart. */
export const tidySupersets = (slots: readonly Slot[]): Slot[] =>
  slots.map((slot, index) => {
    const group = groupOf(slot);
    if (group === undefined) return slot;
    const hasNeighbour = [slots[index - 1], slots[index + 1]].some(
      (each) => groupOf(each) === group,
    );
    return hasNeighbour ? slot : withoutFields(slot, 'superset', 'supersetRest');
  });

const PUSHES = new Set(['horizontalPress', 'overheadPress', 'dip']);
const PULLS = new Set(['row', 'pullUp', 'pulldown']);

/** Two small lifts, or with `compounds` a press and a pull, which rest each other. */
function canPair(a: LiftExercise, b: LiftExercise, compounds: boolean): boolean {
  const [first, second] = [movementOf(a), movementOf(b)];
  if (!isCompoundFamily(first) && !isCompoundFamily(second)) return true;
  return (
    compounds &&
    ((PUSHES.has(first) && PULLS.has(second)) || (PULLS.has(first) && PUSHES.has(second)))
  );
}

/** Rest after the first exercise of a superset, before the second. */
const SWITCH_SECONDS = 15;

/**
 * Neighbours paired into supersets in their order, so a short session fits more work. The first
 * lift, the heaviest of the day, stays alone.
 */
export function pairSupersets(
  slots: readonly Slot[],
  exercises: LiftCatalogue,
  compounds: boolean,
): Slot[] {
  const paired = [...slots];
  let group = 0;
  for (let i = 1; i + 1 < paired.length; i++) {
    const [first, second] = [paired[i]!, paired[i + 1]!];
    const [a, b] = [exercises.get(first.exercise), exercises.get(second.exercise)];
    if (a === undefined || b === undefined || !canPair(a, b, compounds)) continue;
    const superset = String.fromCharCode(0x41 + group++);
    paired[i] = { ...first, superset, supersetRest: SWITCH_SECONDS };
    paired[i + 1] = { ...second, superset };
    i += 1;
  }
  return paired;
}

const isWorking = (set: PlannedSet): boolean => set.type === 'working';
const restOf = ({ rest }: PlannedSet): number => (typeof rest === 'number' ? rest : 120);

/** Seconds the slots take, where the first exercise of a superset rests only to change stations. */
export function smartSeconds(slots: readonly Slot[]): number {
  let seconds = slots.reduce((sum, slot) => sum + estimateSlotSeconds(slot), 0);
  slots.slice(0, -1).forEach((slot, index) => {
    const partner = slots[index + 1]!;
    if (groupOf(slot) === undefined || groupOf(partner) !== groupOf(slot)) return;
    const rounds = plannedSetsOf(partner).filter(isWorking).length;
    for (const set of plannedSetsOf(slot).filter(isWorking).slice(0, rounds))
      seconds -= Math.max(0, restOf(set) - SWITCH_SECONDS);
  });
  return seconds;
}
