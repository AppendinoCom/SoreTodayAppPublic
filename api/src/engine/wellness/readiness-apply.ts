import { withOneMoreInReserve, type ReadinessMark } from '../generator/readiness.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import { applySlotPatch, type JsonRecord } from '../plan/program-day.js';
import { withSets } from '../plan/slot-sets.js';
import { slotIdOf } from '../workout/sheet-types.js';
import { easedCardioSets } from './eased-cardio.js';
import type { StillPlanned } from './readiness-offer.js';
import { setGroups, type Patches } from './readiness-undo.js';

/**
 * What the day's Readiness does to one workout as it starts (the app's `applyReadiness`,
 * docs/wellness/READINESS_PLAN.md 11.4). Held weights change no set: the mark alone holds them.
 * A lighter workout loses the last working set of each lift with three or more, gets one more rep
 * in reserve where the plan sets one, and its cardio is easier.
 */

/** The fewest working sets a lift loses one from. */
const LIGHTER_FROM_SETS = 3;

export interface ReadinessAnswerOf {
  level: 'hold' | 'lighter';
  band: string | null;
  score: number | null;
  /** The answer was about the cardio alone: no lift is cut. */
  cardioOnly: boolean;
}

export interface EasedWorkout {
  mark: ReadinessMark;
  /** The working sets to take out, by slot. */
  removals: { slot_id: string; exercise_id: string; removed: number[] }[];
  /** The set lists each changed slot gets, by slot id, as a patch of it has them. */
  groups: Record<string, JsonRecord>;
}

const isCardio = (slot: JsonRecord): boolean => slot['input'] === 'distance';

/** What a workout has to ease. */
export const partsIn = (slots: readonly JsonRecord[]): StillPlanned => ({
  lifting: slots.some((slot) => !isCardio(slot)),
  cardio: slots.some(isCardio),
});

function removalOf(slot: JsonRecord) {
  const working = plannedSetsOf(slot).filter(({ type }) => type === 'working').length;
  if (working < LIGHTER_FROM_SETS) return [];
  const place = { slot_id: slotIdOf(slot), exercise_id: String(slot['exercise'] ?? '') };
  return [{ ...place, removed: [working - 1] }];
}

/** The slot with its sets eased; the same slot when they stay as planned. */
function easedSlot(slot: JsonRecord, cardioOnly: boolean): JsonRecord {
  if (!isCardio(slot)) return cardioOnly ? slot : withOneMoreInReserve(slot);
  const sets = easedCardioSets(plannedSetsOf(slot));
  return sets === null ? slot : withSets(slot, sets);
}

const isEmpty = (value: object): boolean => Object.keys(value).length === 0;

/** `slots` are the plan the workout is trained by, with what it changed in it already. */
export function easedWorkout(
  slots: readonly JsonRecord[],
  { level, band, score, cardioOnly }: ReadinessAnswerOf,
): EasedWorkout {
  const said = {
    level,
    ...(band !== null && { band }),
    ...(score !== null && { score }),
  };
  if (level === 'hold') return { mark: said, removals: [], groups: {} };
  const changed = slots
    .map((slot) => ({ slot, eased: easedSlot(slot, cardioOnly) }))
    .filter(({ slot, eased }) => slot !== eased);
  const removals = cardioOnly
    ? []
    : slots.filter((slot) => !isCardio(slot)).flatMap((slot) => removalOf(slot));
  const patched = changed.filter(({ slot }) => !isCardio(slot)).map(({ slot }) => slotIdOf(slot));
  const cardio = Object.fromEntries(
    changed
      .filter(({ slot }) => isCardio(slot))
      .map(({ slot }) => [slotIdOf(slot), setGroups(slot)]),
  );
  const removed = Object.fromEntries(removals.map((cut) => [cut.slot_id, cut.removed]));
  return {
    mark: {
      ...said,
      ...(!isEmpty(removed) && { removed }),
      ...(patched.length > 0 && { patched }),
      ...(!isEmpty(cardio) && { cardio }),
    },
    removals,
    groups: Object.fromEntries(
      changed.map(({ slot, eased }) => [slotIdOf(slot), setGroups(eased)]),
    ),
  };
}

/** A free workout's own slots with the eased sets in them. */
export const easedSlots = (
  slots: readonly JsonRecord[],
  { groups }: Pick<EasedWorkout, 'groups'>,
): JsonRecord[] => slots.map((slot) => applySlotPatch(slot, groups[slotIdOf(slot)]));

/** The slots as the eased workout trains them, without the sets it takes out. */
export function shownEased(
  slots: readonly JsonRecord[],
  { groups, removals }: Pick<EasedWorkout, 'groups' | 'removals'>,
): JsonRecord[] {
  const cuts = new Map(removals.map(({ slot_id: id, removed }) => [id, new Set(removed)]));
  return easedSlots(slots, { groups }).map((slot) => {
    const cut = cuts.get(slotIdOf(slot));
    if (cut === undefined) return slot;
    let working = 0;
    const kept = plannedSetsOf(slot).filter(
      ({ type }) => type !== 'working' || !cut.has(working++),
    );
    return withSets(slot, kept);
  });
}

/** A program day's patches of one workout with the eased sets laid over them. */
export function easedPatches(
  patches: Patches,
  { groups }: Pick<EasedWorkout, 'groups'>,
): Record<string, JsonRecord> {
  const eased = Object.entries(groups).map(
    ([id, sets]) => [id, { ...patches[id], ...sets }] as const,
  );
  return { ...patches, ...Object.fromEntries(eased) };
}
