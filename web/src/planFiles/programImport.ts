import { cloneJson } from '../lib/json';
import type {
  ProgramDocument,
  ProgramWeekDocument,
  RoutineDocument,
  SlotDocument,
} from '../editor/model';
import { t } from '../text/text';

function isObject(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function checkSlot(value: unknown, where: string): SlotDocument {
  if (!isObject(value) || typeof value.id !== 'string' || !value.id) {
    throw new Error(t('{where}: every exercise needs an id', { where }));
  }
  if (value.exercise !== undefined && typeof value.exercise !== 'string') {
    throw new Error(t('{where}: exercise must be an exercise id', { where }));
  }
  return value as SlotDocument;
}

function checkDay(value: unknown, index: number): RoutineDocument {
  if (!isObject(value) || typeof value.name !== 'string') {
    throw new Error(t('Day {number} needs an id and a name', { number: index + 1 }));
  }
  const day: RoutineDocument = {
    ...(value as RoutineDocument),
    id: typeof value.id === 'string' && value.id ? value.id : `day-${index + 1}`,
  };
  if (value.slots !== undefined) {
    if (!Array.isArray(value.slots))
      throw new Error(t('Day “{name}”: slots must be a list', { name: day.name }));
    day.slots = value.slots.map((slot, slotIndex) =>
      checkSlot(
        slot,
        t('Day “{name}”, exercise {number}', { name: day.name, number: slotIndex + 1 }),
      ),
    );
  }
  return day;
}

/** Reads an exported program file and prepares it as a new program of this lifter. */
export function parseProgramFile(text: string, newProgramId: string): ProgramDocument {
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    throw new Error(t('This file is not valid JSON'));
  }
  if (isObject(parsed) && isObject(parsed.document) && typeof parsed.document.name === 'string') {
    parsed = parsed.document;
  }
  if (!isObject(parsed) || typeof parsed.name !== 'string' || !parsed.name.trim()) {
    throw new Error(t('A program needs a name at the top level'));
  }
  if (!Array.isArray(parsed.days)) throw new Error(t('A program needs a “days” list'));
  const days = parsed.days.map((day, index) => checkDay(day, index));
  const program: ProgramDocument = cloneJson({
    ...parsed,
    id: newProgramId,
    name: parsed.name.trim(),
    days,
  }) as ProgramDocument;
  if (program.weeks !== undefined) {
    if (!Array.isArray(program.weeks)) throw new Error(t('“weeks” must be a list'));
    program.weeks = program.weeks.map((week: ProgramWeekDocument, index: number) =>
      isObject(week) ? week : { label: t('Week {week}', { week: index + 1 }) },
    );
  }
  return program;
}
