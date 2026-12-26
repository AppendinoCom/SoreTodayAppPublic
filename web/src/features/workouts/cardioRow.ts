import type { LoggedSet, Workout, WorkoutExercise } from '../../api/types';
import { PART_LABEL } from '../../cardio/labels';
import type { PartKind } from '../../cardio/types';
import type { PlannedSet, SlotDocument } from '../../editor/model';
import { setTypeOf, slotSets } from '../../editor/sets';

/** A part of the planned session with what was logged for it; null when it was not run. */
export interface CardioPhase {
  kind: PartKind;
  /** `Work 3/7`, `Cool-down`. */
  name: string;
  logged: LoggedSet | null;
}

interface PlannedPart extends PlannedSet {
  cardio?: { kind?: PartKind; block?: number };
}

function namesOf(parts: readonly PlannedPart[]): string[] {
  const rounds = new Map<number, number>();
  for (const { cardio } of parts)
    if (cardio?.kind === 'work' && cardio.block !== undefined)
      rounds.set(cardio.block, (rounds.get(cardio.block) ?? 0) + 1);
  const round = new Map<number, number>();
  return parts.map(({ cardio }) => {
    const label = PART_LABEL[cardio?.kind ?? 'steady'] ?? PART_LABEL.steady;
    const block = cardio?.block;
    if (block === undefined || !rounds.has(block)) return label;
    if (cardio?.kind === 'work') round.set(block, (round.get(block) ?? 0) + 1);
    return `${label} ${round.get(block) ?? 1}/${rounds.get(block)}`;
  });
}

/**
 * The parts of the session an exercise was planned as, beside what was logged of each: matched by
 * their kind of set and place, as the app does. Null when the plan is not a session with parts.
 */
export function phasesOf(workout: Workout, row: WorkoutExercise): CardioPhase[] | null {
  const slots = (workout.plan?.slots ?? []) as SlotDocument[];
  const slot = slots.find(({ id }) => id === row.slot_id);
  if (!slot) return null;
  const { warmups, working, intensity } = slotSets(slot);
  const parts = [...warmups, ...working, ...intensity] as PlannedPart[];
  if (parts.length < 2 || !parts.every(({ cardio }) => cardio !== undefined)) return null;
  const names = namesOf(parts);
  const places = new Map<string, number>();
  return parts.map((part, i) => {
    const type = setTypeOf(part);
    const place = places.get(type) ?? 0;
    places.set(type, place + 1);
    const logged = row.sets.find((set) => set.type === type && set.set_index === place);
    return { kind: part.cardio?.kind ?? 'steady', name: names[i]!, logged: logged ?? null };
  });
}

/** The logged sets the plan has no part for. */
export function extraSets(row: WorkoutExercise, phases: readonly CardioPhase[]): LoggedSet[] {
  const planned = new Set(phases.map(({ logged }) => logged?.id));
  return row.sets.filter(({ id }) => !planned.has(id));
}
