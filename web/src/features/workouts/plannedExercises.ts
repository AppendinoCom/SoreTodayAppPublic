import type { LiveExercise, Workout } from '../../api/types';
import type { SlotDocument } from '../../editor/model';
import { percentWords, type PercentWords } from '../../editor/percent';
import { cardioText, commonEffort, slotSets } from '../../editor/sets';
import type { EffortShown } from '../../prefs/effort';
import { countOfSets, countOfWarmups } from '../../text/counts';

export interface PlannedExercise {
  slotId: string;
  exerciseId: string;
  /** What the plan asks for: `3 × 10-12 · 75% 1RM · RIR 1`, `2 warm-ups · 3 sets`. */
  target: string;
}

function targetOf(slot: SlotDocument, effort: EffortShown, percent: PercentWords): string {
  const cardio = cardioText(slot);
  if (cardio !== null) return cardio;
  const { warmups, working } = slotSets(slot);
  const reps = new Set(working.map((set) => set.reps ?? ''));
  const [onlyReps] = [...reps];
  const sets =
    working.length === 0
      ? null
      : reps.size === 1 && onlyReps
        ? `${working.length} × ${onlyReps}`
        : countOfSets(working.length);
  const aim = working.every((set) => set.rir != null) ? commonEffort(working, effort) : null;
  const warm = warmups.length > 0 ? countOfWarmups(warmups.length) : null;
  return [warm, sets, percent(slot), aim].filter(Boolean).join(' · ');
}

/** A slot of the plan with the exercise done in it. */
interface PlannedSlot {
  slot: SlotDocument;
  exerciseId: string;
}

interface PlannedContext {
  effort?: EffortShown;
  percent?: PercentWords;
  /** The exercises of the workout as it stands, where they are read: also of a program day. */
  sheet?: readonly Pick<LiveExercise, 'exercise_id' | 'slot'>[] | undefined;
}

function slotsOf(workout: Workout, sheet: PlannedContext['sheet']): PlannedSlot[] {
  if (sheet !== undefined)
    return sheet.flatMap(({ exercise_id: exerciseId, slot }) =>
      slot === null ? [] : [{ slot: slot as SlotDocument, exerciseId }],
    );
  const slots = (workout.plan?.slots ?? []) as SlotDocument[];
  return slots.flatMap((slot) => (slot.exercise ? [{ slot, exerciseId: slot.exercise }] : []));
}

/**
 * The exercises of the workout's plan that have no row yet: a workout started from a routine
 * shows them with their target until the first set is logged. A row is of a slot by the slot id it
 * carries (the app's `buildWorkoutSheets`), so a set must be logged with its `slotId`.
 */
export function plannedExercises(
  workout: Workout,
  { effort = 'rir', percent = percentWords(), sheet }: PlannedContext = {},
): PlannedExercise[] {
  const started = new Set(workout.exercises.map((row) => row.slot_id));
  return slotsOf(workout, sheet)
    .filter(({ slot }) => !started.has(slot.id))
    .map(({ slot, exerciseId }) => ({
      slotId: slot.id,
      exerciseId,
      target: targetOf(slot, effort, percent),
    }));
}
