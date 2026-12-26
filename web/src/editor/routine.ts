import { withSuperset } from './sets';
import type { Loose, RoutineDocument, SlotDocument } from './model';
import { t } from '../text/text';

export const routineSlots = (routine: RoutineDocument): SlotDocument[] => routine.slots ?? [];

export function newRoutine(id: string, name = t('New routine')): RoutineDocument {
  return { id, name };
}

export function renameRoutine(routine: RoutineDocument, name: string): RoutineDocument {
  return { ...routine, name };
}

/** The routine with [note]; a blank one takes it off. */
export function setRoutineNote(routine: RoutineDocument, note: string): RoutineDocument {
  const next: RoutineDocument = { ...routine };
  if (note.trim() === '') delete next.note;
  else next.note = note;
  return next;
}

export function setRoutineProgression(routine: RoutineDocument, rule: string): RoutineDocument {
  const next: RoutineDocument = { ...routine };
  if (rule === '' || rule === 'none') delete next.progression;
  else next.progression = rule;
  return next;
}

/** Whether effort is tracked in this routine; empty to follow the setting. */
export function setRoutineEffort(routine: RoutineDocument, effort: string): RoutineDocument {
  const next: RoutineDocument = { ...routine };
  if (effort === '') delete next.effort;
  else next.effort = effort;
  return next;
}

function withSlots(routine: RoutineDocument, slots: SlotDocument[]): RoutineDocument {
  const next: RoutineDocument = { ...routine };
  if (slots.length === 0) delete next.slots;
  else next.slots = slots;
  return next;
}

/** What to do to a day, in whichever weeks it reaches, and how Undo calls it. */
export type DayEdit = (
  change: (day: RoutineDocument) => RoutineDocument,
  label: string,
  key?: string,
) => void;

export function addSlot(routine: RoutineDocument, slot: SlotDocument): RoutineDocument {
  const slots = [...routineSlots(routine)];
  slots.push(slot);
  return withSlots(routine, slots);
}

export function updateSlot(routine: RoutineDocument, slot: SlotDocument): RoutineDocument {
  return withSlots(
    routine,
    routineSlots(routine).map((current) => (current.id === slot.id ? slot : current)),
  );
}

export function removeSlot(routine: RoutineDocument, slotId: string): RoutineDocument {
  const removed = routineSlots(routine).find((slot) => slot.id === slotId);
  if (!removed) return routine;
  const remaining = routineSlots(routine).filter((slot) => slot.id !== slotId);
  return withoutLonelyGroup(withSlots(routine, remaining), removed.superset ?? null);
}

export function freeGroupName(routine: RoutineDocument): string {
  const taken = new Set(
    routineSlots(routine)
      .map((slot) => slot.superset)
      .filter(Boolean),
  );
  for (let code = 'A'.charCodeAt(0); code <= 'Z'.charCodeAt(0); code += 1) {
    const name = String.fromCharCode(code);
    if (!taken.has(name)) return name;
  }
  return `S${taken.size + 1}`;
}

export function canGroupWithNext(routine: RoutineDocument, slotId: string): boolean {
  const slots = routineSlots(routine);
  const index = slots.findIndex((slot) => slot.id === slotId);
  if (index < 0 || index + 1 >= slots.length) return false;
  const group = slots[index]?.superset;
  return group === undefined || group !== slots[index + 1]?.superset;
}

export function groupWithNext(routine: RoutineDocument, slotId: string): RoutineDocument {
  if (!canGroupWithNext(routine, slotId)) return routine;
  const slots = routineSlots(routine);
  const index = slots.findIndex((slot) => slot.id === slotId);
  const upper = slots[index];
  const lower = slots[index + 1];
  if (!upper || !lower) return routine;
  const group = upper.superset ?? lower.superset ?? freeGroupName(routine);
  const merged = lower.superset;
  return withSlots(
    routine,
    slots.map((slot) =>
      slot.id === upper.id ||
      slot.id === lower.id ||
      (merged !== undefined && slot.superset === merged)
        ? withSuperset(slot, group)
        : slot,
    ),
  );
}

function withoutLonelyGroup(routine: RoutineDocument, group: string | null): RoutineDocument {
  if (!group) return routine;
  const members = routineSlots(routine).filter((slot) => slot.superset === group);
  if (members.length !== 1) return routine;
  const only = members[0];
  if (!only) return routine;
  return updateSlot(routine, withSuperset(only, null));
}

/** Moves a slot, joining a superset only when placed between its members. */
export function moveSlot(routine: RoutineDocument, from: number, to: number): RoutineDocument {
  const slots = [...routineSlots(routine)];
  const slot = slots[from];
  if (!slot) return routine;
  slots.splice(from, 1);
  const at = Math.max(0, Math.min(to, slots.length));
  const above = at > 0 ? slots[at - 1]?.superset : undefined;
  const below = at < slots.length ? slots[at]?.superset : undefined;
  const own = slot.superset;
  const group =
    above !== undefined && above === below
      ? above
      : own !== undefined && (own === above || own === below)
        ? own
        : null;
  const moved = group === own ? slot : withSuperset(slot, group);
  slots.splice(at, 0, moved);
  return withoutLonelyGroup(withSlots(routine, slots), own ?? null);
}

/** Fields that are not slot identity or week membership; used by week patches. */
export function slotFields(slot: SlotDocument): Loose {
  const fields: Loose = { ...slot };
  delete fields.id;
  delete fields.weeks;
  return fields;
}
