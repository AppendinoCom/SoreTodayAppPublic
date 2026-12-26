import { cloneJson, jsonEqual } from '../lib/json';
import type {
  Loose,
  ProgramDocument,
  ProgramWeekDocument,
  RoutineDocument,
  SlotDocument,
} from './model';
import { setRoutineProgression, slotFields } from './routine';
import { t } from '../text/text';

export interface DayState {
  name: string;
  order: string[];
  slots: Record<string, Loose>;
}

/** Which weeks an edit of a day reaches: one week, or all weeks of the program. */
export type WeekScope = number | 'all';

export const weekCountOf = (program: ProgramDocument): number => program.weeks?.length ?? 0;

export const weekOf = (program: ProgramDocument, weekNumber: number): ProgramWeekDocument =>
  program.weeks?.[weekNumber - 1] ?? {};

export function slotInWeek(slot: SlotDocument, weekNumber: number): boolean {
  return slot.weeks === undefined || slot.weeks.includes(weekNumber);
}

function ordered<S extends { id: string }>(slots: S[], order: string[] | undefined): S[] {
  if (!order) return slots;
  const rank = new Map(order.map((id, index) => [id, index]));
  return slots
    .map((slot, index) => ({ slot, index }))
    .sort((a, b) => {
      const left = rank.get(a.slot.id) ?? order.length;
      const right = rank.get(b.slot.id) ?? order.length;
      return left !== right ? left - right : a.index - b.index;
    })
    .map((entry) => entry.slot);
}

/** Applies a JSON merge patch of slot fields; null removes a field. Identity and weeks stay. */
export function applySlotPatch(slot: SlotDocument, patch: Loose | undefined): SlotDocument {
  if (!patch) return slot;
  const next: Loose = { ...slot };
  for (const [key, value] of Object.entries(patch)) {
    if (key === 'id' || key === 'weeks') continue;
    if (value === null) delete next[key];
    else if (value !== undefined) next[key] = cloneJson(value);
  }
  return next as SlotDocument;
}

/** The day a program prescribes for a week (1-based); a program without weeks yields its base. */
export function resolveProgramDay(
  program: ProgramDocument,
  weekNumber: number,
  dayId: string,
): RoutineDocument {
  const day = program.days.find((candidate) => candidate.id === dayId) ?? {
    id: dayId,
    name: t('Day'),
    slots: [],
  };
  const week =
    weekNumber >= 1 && weekNumber <= weekCountOf(program) ? weekOf(program, weekNumber) : {};
  const present = (day.slots ?? []).filter((slot) => slotInWeek(slot, weekNumber));
  const slots = ordered(present, week.order?.[dayId]).map((slot) =>
    applySlotPatch(slot, week.patches?.[slot.id]),
  );
  return {
    ...cloneJson(day),
    name: week.dayNames?.[dayId] ?? day.name,
    slots,
  };
}

export function dayStateOf(routine: RoutineDocument): DayState {
  const slots = routine.slots ?? [];
  return {
    name: routine.name,
    order: slots.map((slot) => slot.id),
    slots: Object.fromEntries(slots.map((slot) => [slot.id, cloneJson(slotFields(slot))])),
  };
}

export function stateToRoutine(state: DayState, baseDay: RoutineDocument): RoutineDocument {
  return {
    ...cloneJson(baseDay),
    name: state.name,
    slots: state.order.map((id) => ({ id, ...cloneJson(state.slots[id] ?? {}) })),
  };
}

function changedKeys(before: Loose, after: Loose): string[] {
  const keys = new Set([...Object.keys(before), ...Object.keys(after)]);
  return [...keys].filter((key) => !jsonEqual(before[key], after[key]));
}

function patchOf(base: Loose, wanted: Loose): Loose {
  const patch: Loose = {};
  for (const key of changedKeys(base, wanted)) {
    patch[key] = wanted[key] === undefined ? null : cloneJson(wanted[key]);
  }
  return patch;
}

function sharedFields(old: Loose | undefined, inWeeks: Loose[]): Loose {
  const fields: Loose = { ...(old ? cloneJson(old) : {}) };
  const keys = new Set([...Object.keys(fields), ...inWeeks.flatMap((week) => Object.keys(week))]);
  for (const key of keys) {
    const first = inWeeks[0]?.[key];
    const isShared = inWeeks.every((week) => jsonEqual(week[key], first));
    if (!isShared && old !== undefined) continue;
    if (first === undefined || first === null) delete fields[key];
    else fields[key] = cloneJson(first);
  }
  return fields;
}

function sharedOrder(
  oldDay: RoutineDocument,
  present: string[],
  states: Record<number, DayState>,
  numbers: number[],
): string[] {
  const old = (oldDay.slots ?? []).map((slot) => slot.id).filter((id) => present.includes(id));
  const kept = [...old, ...present.filter((id) => !old.includes(id))];
  const fits = (order: string[]) =>
    numbers.every((number) => {
      const state = states[number];
      if (!state) return true;
      return jsonEqual(
        state.order,
        order.filter((id) => id in state.slots),
      );
    });
  if (fits(kept)) return kept;
  for (const number of numbers) {
    const order = states[number]?.order ?? [];
    const candidate = [...order, ...kept.filter((id) => !order.includes(id))];
    if (fits(candidate)) return candidate;
  }
  return kept;
}

function naturalOrder(day: RoutineDocument, state: DayState): string[] {
  return (day.slots ?? []).map((slot) => slot.id).filter((id) => id in state.slots);
}

function weekPatches(
  week: ProgramWeekDocument,
  state: DayState,
  baseSlots: Record<string, Loose>,
  rewritten: Set<string>,
): Record<string, Loose> {
  const patches: Record<string, Loose> = {};
  for (const [key, value] of Object.entries(week.patches ?? {})) {
    if (!rewritten.has(key)) patches[key] = cloneJson(value);
  }
  for (const id of state.order) {
    const base = baseSlots[id];
    const wanted = state.slots[id];
    if (!base || !wanted) continue;
    const patch = patchOf(base, wanted);
    if (Object.keys(patch).length > 0) patches[id] = patch;
  }
  return patches;
}

function weekAfterEdit(
  week: ProgramWeekDocument,
  state: DayState,
  day: RoutineDocument,
  baseSlots: Record<string, Loose>,
  rewritten: Set<string>,
): ProgramWeekDocument {
  const next: ProgramWeekDocument = { ...cloneJson(week) };
  const dayNames = { ...(week.dayNames ?? {}) };
  delete dayNames[day.id];
  if (state.name !== day.name) dayNames[day.id] = state.name;
  if (Object.keys(dayNames).length === 0) delete next.dayNames;
  else next.dayNames = dayNames;

  const order = { ...(week.order ?? {}) };
  delete order[day.id];
  if (!jsonEqual(naturalOrder(day, state), state.order)) order[day.id] = [...state.order];
  if (Object.keys(order).length === 0) delete next.order;
  else next.order = order;

  const patches = weekPatches(week, state, baseSlots, rewritten);
  if (Object.keys(patches).length === 0) delete next.patches;
  else next.patches = patches;
  return next;
}

/** Writes what one day reads in every week back into the program: base plus week overrides. */
export function rewriteDay(
  program: ProgramDocument,
  dayId: string,
  states: Record<number, DayState>,
): ProgramDocument {
  const oldDay = program.days.find((day) => day.id === dayId) ?? {
    id: dayId,
    name: t('Day'),
    slots: [],
  };
  const numbers = Object.keys(states)
    .map(Number)
    .sort((a, b) => a - b);
  const presence = new Map<string, number[]>();
  for (const number of numbers) {
    for (const id of states[number]?.order ?? []) {
      presence.set(id, [...(presence.get(id) ?? []), number]);
    }
  }
  const oldFields = new Map((oldDay.slots ?? []).map((slot) => [slot.id, slotFields(slot)]));
  const baseSlots: Record<string, Loose> = {};
  for (const [id, present] of presence) {
    const inWeeks = present
      .map((number) => states[number]?.slots[id])
      .filter((fields): fields is Loose => fields !== undefined);
    baseSlots[id] = sharedFields(oldFields.get(id), inWeeks);
  }
  const order = sharedOrder(oldDay, [...presence.keys()], states, numbers);
  const names = numbers.map((number) => states[number]?.name ?? oldDay.name);
  const name = names.every((value) => value === names[0]) ? (names[0] ?? oldDay.name) : oldDay.name;
  const slots: SlotDocument[] = order.map((id) => {
    const slot: SlotDocument = { id, ...cloneJson(baseSlots[id] ?? {}) };
    const present = presence.get(id) ?? [];
    if (present.length < numbers.length) slot.weeks = [...present].sort((a, b) => a - b);
    return slot;
  });
  const day: RoutineDocument = { ...cloneJson(oldDay), name };
  if (slots.length === 0) delete day.slots;
  else day.slots = slots;
  const rewritten = new Set([...oldFields.keys(), ...presence.keys()]);
  const days = program.days.map((candidate) => (candidate.id === dayId ? day : candidate));
  if (weekCountOf(program) === 0) return { ...program, days };
  const weeks = (program.weeks ?? []).map((week, index) => {
    const state = states[index + 1];
    return state ? weekAfterEdit(week, state, day, baseSlots, rewritten) : week;
  });
  return { ...program, days, weeks };
}

function weeksOfScope(scope: WeekScope | readonly number[], count: number): number[] {
  if (count === 0) return [1];
  if (scope === 'all') return Array.from({ length: count }, (_, index) => index + 1);
  if (typeof scope === 'number') return [Math.min(Math.max(scope, 1), count)];
  return scope.filter((week) => week >= 1 && week <= count);
}

/** Applies an edit of one day to some weeks, each as it is, and writes the result back. */
export function applyDayEdit(
  program: ProgramDocument,
  dayId: string,
  scope: WeekScope | readonly number[],
  transform: (day: RoutineDocument, week: number) => RoutineDocument,
): ProgramDocument {
  const baseDay = program.days.find((day) => day.id === dayId);
  if (!baseDay) return program;
  const count = weekCountOf(program);
  const numbers = weeksOfScope('all', count);
  const states: Record<number, DayState> = {};
  for (const number of numbers) {
    states[number] = dayStateOf(resolveProgramDay(program, number, dayId));
  }
  for (const number of weeksOfScope(scope, count)) {
    const state = states[number];
    if (!state) continue;
    const next = transform(stateToRoutine(state, baseDay), number);
    states[number] = dayStateOf(next);
  }
  return rewriteDay(program, dayId, states);
}

/** Renames a day in the base document and clears week overrides of that name. */
export function renameDayBase(
  program: ProgramDocument,
  dayId: string,
  name: string,
): ProgramDocument {
  const days = program.days.map((day) => (day.id === dayId ? { ...day, name } : day));
  const weeks = program.weeks?.map((week) => {
    if (!week.dayNames?.[dayId]) return week;
    const dayNames = { ...week.dayNames };
    delete dayNames[dayId];
    const next: ProgramWeekDocument = { ...week };
    if (Object.keys(dayNames).length === 0) delete next.dayNames;
    else next.dayNames = dayNames;
    return next;
  });
  return weeks ? { ...program, days, weeks } : { ...program, days };
}

/**
 * Changes what a day keeps for every week: its note and its rule. Weeks cannot
 * override these, so they are written to the base day and not through a week.
 */
export function changeDayBase(
  program: ProgramDocument,
  dayId: string,
  change: (day: RoutineDocument) => RoutineDocument,
): ProgramDocument {
  return {
    ...program,
    days: program.days.map((day) => (day.id === dayId ? change(day) : day)),
  };
}

export const setDayProgression = (
  program: ProgramDocument,
  dayId: string,
  rule: string,
): ProgramDocument => changeDayBase(program, dayId, (day) => setRoutineProgression(day, rule));
