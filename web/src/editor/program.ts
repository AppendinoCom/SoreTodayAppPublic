import { weekName as numberedWeek, type PlanUnit } from './planUnit';
import { copyName } from '../lib/format';
import { cloneJson } from '../lib/json';
import {
  newId,
  type ProgramDocument,
  type ProgramWeekDocument,
  type RoutineDocument,
  type SlotDocument,
  type WeekKind,
} from './model';
import { resolveProgramDay, weekCountOf, weekOf } from './programResolve';
import { copyKey, weekKeysOf, withWeekKeys } from './weekKeys';
import { t } from '../text/text';

export const programWeeks = (program: ProgramDocument): ProgramWeekDocument[] =>
  program.weeks ?? [];
export const programDays = (program: ProgramDocument): RoutineDocument[] => program.days;

/** A program made from nothing: days without exercises, and weeks only when they are asked for. */
export function newProgram(
  id: string,
  { name = t('New program'), days = 1, weeks = 0 } = {},
): ProgramDocument {
  return {
    id,
    name,
    days: Array.from({ length: days }, (_, i) => ({
      id: newId(),
      name: t('Day {number}', { number: i + 1 }),
    })),
    ...(weeks > 0 && { weeks: Array.from({ length: weeks }, () => ({})) }),
  };
}

/** The same plan as another program; days and slots keep their ids, which are the program's own. */
export const duplicateProgram = (program: ProgramDocument, id: string): ProgramDocument => ({
  ...cloneJson(program),
  id,
  name: copyName(program.name),
});

export function renameProgram(program: ProgramDocument, name: string): ProgramDocument {
  return { ...program, name };
}

export function describeProgram(
  program: ProgramDocument,
  shortDescription: string,
  description: string,
): ProgramDocument {
  const next: ProgramDocument = { ...program };
  if (shortDescription.trim()) next.shortDescription = shortDescription;
  else delete next.shortDescription;
  if (description.trim()) next.description = description;
  else delete next.description;
  return next;
}

export function setProgramVersion(program: ProgramDocument, version: string): ProgramDocument {
  const next: ProgramDocument = { ...program };
  if (version.trim()) next.version = version;
  else delete next.version;
  return next;
}

export function setProgramEffort(program: ProgramDocument, effort: string): ProgramDocument {
  const next: ProgramDocument = { ...program };
  if (effort === 'on' || effort === 'off') next.effort = effort;
  else delete next.effort;
  return next;
}

export function addDay(program: ProgramDocument): ProgramDocument {
  const day: RoutineDocument = {
    id: newId(),
    name: t('Day {number}', { number: program.days.length + 1 }),
  };
  return { ...program, days: [...program.days, day] };
}

function withoutKey<T extends Record<string, unknown>>(value: T, keys: Set<string>): T {
  return Object.fromEntries(Object.entries(value).filter(([key]) => !keys.has(key))) as T;
}

export function removeDay(program: ProgramDocument, dayId: string): ProgramDocument {
  const day = program.days.find((candidate) => candidate.id === dayId);
  if (!day) return program;
  const slotIds = new Set((day.slots ?? []).map((slot) => slot.id));
  const days = program.days.filter((candidate) => candidate.id !== dayId);
  const weeks = program.weeks?.map((week) => {
    const next: ProgramWeekDocument = { ...week };
    if (week.dayNames) {
      const names = withoutKey(week.dayNames, new Set([dayId]));
      if (Object.keys(names).length === 0) delete next.dayNames;
      else next.dayNames = names;
    }
    if (week.order) {
      const order = withoutKey(week.order, new Set([dayId]));
      if (Object.keys(order).length === 0) delete next.order;
      else next.order = order;
    }
    if (week.patches) {
      const patches = withoutKey(week.patches, slotIds);
      if (Object.keys(patches).length === 0) delete next.patches;
      else next.patches = patches;
    }
    return next;
  });
  const next: ProgramDocument = { ...program, days };
  if (weeks) next.weeks = weeks;
  if (Array.isArray(program.schedule)) {
    next.schedule = (program.schedule as Record<string, unknown>[]).map((entry) => {
      if (entry?.day !== dayId) return entry;
      const copy = { ...entry };
      delete copy.day;
      return copy;
    });
  }
  return next;
}

export function moveDay(program: ProgramDocument, from: number, to: number): ProgramDocument {
  const days = [...program.days];
  const day = days[from];
  if (!day) return program;
  days.splice(from, 1);
  days.splice(Math.max(0, Math.min(to, days.length)), 0, day);
  return { ...program, days };
}

export function duplicateDay(program: ProgramDocument, dayId: string): ProgramDocument {
  const index = program.days.findIndex((day) => day.id === dayId);
  if (index < 0) return program;
  const source = program.days[index];
  if (!source) return program;
  const ids = new Map<string, string>();
  for (const slot of source.slots ?? []) ids.set(slot.id, newId());
  const copy: RoutineDocument = {
    ...cloneJson(source),
    id: newId(),
    name: t('{name} copy', { name: source.name }),
    slots: source.slots?.map((slot) => ({ ...cloneJson(slot), id: ids.get(slot.id) ?? newId() })),
  };
  const days = [...program.days];
  days.splice(index + 1, 0, copy);
  const weeks = program.weeks?.map((week) => {
    const next = cloneJson(week);
    if (week.order?.[dayId]) {
      next.order = {
        ...(next.order ?? {}),
        [copy.id]: week.order[dayId].map((id) => ids.get(id) ?? id),
      };
    }
    if (week.patches) {
      for (const [oldId, fresh] of ids) {
        if (week.patches[oldId])
          next.patches = { ...(next.patches ?? {}), [fresh]: cloneJson(week.patches[oldId]) };
      }
    }
    return next;
  });
  return weeks ? { ...program, days, weeks } : { ...program, days };
}

/** The weeks that carry the same block name as `weekNumber`, itself included (`weeksOfBlock`). */
export function weeksOfBlock(program: ProgramDocument, weekNumber: number): number[] {
  const { label } = weekOf(program, weekNumber);
  return (program.weeks ?? []).flatMap((week, index) =>
    index + 1 === weekNumber || (label && week.label === label) ? [index + 1] : [],
  );
}

export function weekKindOfLabel(label: string | null | undefined): WeekKind {
  const text = (label ?? '').toLowerCase();
  if (text.includes('deload')) return 'deload';
  if (/\bintro\b/.test(text)) return 'intro';
  return 'normal';
}

export function weekKindOf(week: ProgramWeekDocument): WeekKind {
  return week.kind ?? weekKindOfLabel(week.label);
}

export function weekName(
  week: ProgramWeekDocument,
  weekNumber: number,
  unit: PlanUnit = 'Week',
): string {
  const label = week.label?.trim();
  return label ? label : numberedWeek(unit, weekNumber);
}

/** Empty weeks at the end; the first one of a program without weeks is the one it repeats. */
export function addWeek(program: ProgramDocument, count = 1): ProgramDocument {
  const added = Array.from({ length: count }, (): ProgramWeekDocument => ({}));
  const keys = [...weekKeysOf(program), ...added.map(() => newId())];
  const weeks = [...programWeeks(program), ...added];
  return withWeekKeys({ ...program, weeks }, keys.slice(0, weeks.length));
}

function normalizeSlotWeeks(
  program: ProgramDocument,
  mapWeeks: (weeks: number[]) => number[],
): ProgramDocument {
  const total = weekCountOf(program);
  const removed = new Set<string>();
  const days = program.days.map((day) => {
    if (!day.slots) return day;
    const slots: SlotDocument[] = [];
    for (const slot of day.slots) {
      if (slot.weeks === undefined) {
        slots.push(slot);
        continue;
      }
      const mapped = [...new Set(mapWeeks(slot.weeks))].sort((a, b) => a - b);
      if (mapped.length === 0) {
        removed.add(slot.id);
        continue;
      }
      const next: SlotDocument = { ...slot };
      if (mapped.length >= total) delete next.weeks;
      else next.weeks = mapped;
      slots.push(next);
    }
    const nextDay: RoutineDocument = { ...day };
    if (slots.length === 0) delete nextDay.slots;
    else nextDay.slots = slots;
    return nextDay;
  });
  const weeks = program.weeks?.map((week) => {
    const next: ProgramWeekDocument = { ...week };
    if (week.order) {
      const order = Object.fromEntries(
        Object.entries(week.order).map(([dayId, ids]) => [
          dayId,
          ids.filter((id) => !removed.has(id)),
        ]),
      );
      next.order = order;
    }
    if (week.patches) {
      const patches = withoutKey(week.patches, removed);
      if (Object.keys(patches).length === 0) delete next.patches;
      else next.patches = patches;
    }
    return next;
  });
  return weeks ? { ...program, days, weeks } : { ...program, days };
}

export function duplicateWeek(program: ProgramDocument, weekNumber: number): ProgramDocument {
  const count = weekCountOf(program);
  if (weekNumber < 1 || weekNumber > count) return program;
  const weeks = [...programWeeks(program)];
  weeks.splice(weekNumber, 0, cloneJson(weeks[weekNumber - 1] ?? {}));
  const keys = weekKeysOf(program);
  keys.splice(weekNumber, 0, copyKey(keys[weekNumber - 1] ?? ''));
  const withWeeks = withWeekKeys({ ...program, weeks }, keys);
  return normalizeSlotWeeks(withWeeks, (numbers) => {
    const mapped = numbers.map((number) => (number <= weekNumber ? number : number + 1));
    if (numbers.includes(weekNumber)) mapped.push(weekNumber + 1);
    return mapped;
  });
}

export function removeWeek(program: ProgramDocument, weekNumber: number): ProgramDocument {
  const count = weekCountOf(program);
  if (count <= 1 || weekNumber < 1 || weekNumber > count) return program;
  const weeks = [...programWeeks(program)];
  weeks.splice(weekNumber - 1, 1);
  const keys = weekKeysOf(program).filter((_, index) => index !== weekNumber - 1);
  return normalizeSlotWeeks(withWeekKeys({ ...program, weeks }, keys), (numbers) =>
    numbers
      .filter((number) => number !== weekNumber)
      .map((number) => (number < weekNumber ? number : number - 1)),
  );
}

/** Moves the week at place `from` to place `to` (from 1) with everything that is its own. */
export function moveWeek(program: ProgramDocument, from: number, to: number): ProgramDocument {
  const count = weekCountOf(program);
  if (from === to || [from, to].some((week) => week < 1 || week > count)) return program;
  const order = Array.from({ length: count }, (_, index) => index + 1);
  order.splice(to - 1, 0, ...order.splice(from - 1, 1));
  const weeks = order.map((week) => weekOf(program, week));
  const before = weekKeysOf(program);
  const keys = order.map((week) => before[week - 1] ?? '');
  return normalizeSlotWeeks(withWeekKeys({ ...program, weeks }, keys), (numbers) =>
    numbers.map((week) => order.indexOf(week) + 1),
  );
}

export interface WeekChange {
  label?: string;
  note?: string;
  kind?: WeekKind;
  /** The name goes to every week of the block; a note and a kind belong to their week alone. */
  wholeBlock?: boolean;
}

function changedWeek(
  week: ProgramWeekDocument,
  change: Omit<WeekChange, 'wholeBlock'>,
): ProgramWeekDocument {
  const next: ProgramWeekDocument = { ...week };
  for (const field of ['label', 'note'] as const) {
    const text = change[field]?.trim();
    if (text) next[field] = text;
    else if (text === '') delete next[field];
  }
  const { kind } = change;
  // "Normal" is kept once picked: a light week without a kind would read as a deload in the app.
  if (kind === 'normal' || (kind && kind !== weekKindOfLabel(next.label))) next.kind = kind;
  else if (kind) delete next.kind;
  return next;
}

export function updateWeek(
  program: ProgramDocument,
  weekNumber: number,
  { wholeBlock = false, ...change }: WeekChange,
): ProgramDocument {
  const count = weekCountOf(program);
  if (weekNumber < 1 || weekNumber > count) return program;
  const { label } = change;
  const block = wholeBlock && label !== undefined ? weeksOfBlock(program, weekNumber) : [];
  const weeks = programWeeks(program).map((week, index) => {
    if (index + 1 === weekNumber) return changedWeek(week, change);
    return label !== undefined && block.includes(index + 1) ? changedWeek(week, { label }) : week;
  });
  return { ...program, weeks };
}

export function flattenWeeks(program: ProgramDocument): ProgramDocument {
  if (weekCountOf(program) !== 1) return program;
  const days = program.days.map((day) => {
    const resolved = resolveProgramDay(program, 1, day.id);
    const next: RoutineDocument = { ...cloneJson(day), name: resolved.name };
    const slots = (resolved.slots ?? []).map((slot) => {
      const copy: SlotDocument = { ...slot };
      delete copy.weeks;
      return copy;
    });
    if (slots.length > 0) next.slots = slots;
    else delete next.slots;
    return next;
  });
  const next = withWeekKeys({ ...program, days }, weekKeysOf(program));
  delete next.weeks;
  return next;
}

/** Moves a day's name and slot order back to what the base already says (for clean patches). */
export function weekDiffersFromBase(program: ProgramDocument, weekNumber: number): boolean {
  const week = weekOf(program, weekNumber);
  return Boolean(
    (week.label && week.label.trim()) ||
    (week.note && week.note.trim()) ||
    (week.kind && week.kind !== 'normal') ||
    (week.dayNames && Object.keys(week.dayNames).length) ||
    (week.order && Object.keys(week.order).length) ||
    (week.patches && Object.keys(week.patches).length),
  );
}
