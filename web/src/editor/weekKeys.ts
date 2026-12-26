import { newId, type ProgramDocument } from './model';

/**
 * Which week is which while a program is edited: the lifter's swaps go with their week, so a save
 * says where each week was before (`weeks_from` of PATCH /v1/programs). A week keeps its key
 * through every edit, a copy carries the key it was made from in front of its own. The keys live
 * in the draft only (`weekKeys`) and never leave this page.
 */
const COPY = '/';

/** A program just loaded has its weeks by their numbers; one without weeks is one week. */
export function weekKeysOf(program: ProgramDocument): string[] {
  const count = Math.max(1, program.weeks?.length ?? 0);
  return Array.from({ length: count }, (_, index) => program.weekKeys?.[index] ?? `${index + 1}`);
}

export const copyKey = (key: string): string => `${key}${COPY}${newId()}`;

/** The program with its weeks keyed by `keys`. */
export const withWeekKeys = (program: ProgramDocument, keys: string[]): ProgramDocument => ({
  ...program,
  weekKeys: keys,
});

/** The place (from 1) of a week or of the one it was copied from; null for a new one. */
function placeOf(key: string, keys: readonly string[]): number | null {
  const at = keys.indexOf(key);
  if (at >= 0) return at + 1;
  const parent = key.lastIndexOf(COPY);
  return parent < 0 ? null : placeOf(key.slice(0, parent), keys);
}

/** For each week of the draft, the number it has in the saved program. */
export function weeksFrom(draft: ProgramDocument, saved: ProgramDocument): (number | null)[] {
  const keys = weekKeysOf(saved);
  return weekKeysOf(draft).map((key) => placeOf(key, keys));
}

/** The program as it is stored, without what only this page knows. */
export function withoutWeekKeys(program: ProgramDocument): ProgramDocument {
  const document = { ...program };
  delete document.weekKeys;
  return document;
}

/** The draft as it reads once the saved program is loaded afresh, its weeks by their numbers. */
export function rekeyed(draft: ProgramDocument, saved: ProgramDocument): ProgramDocument {
  if (draft.weekKeys === undefined && saved.weekKeys === undefined) return draft;
  const from = weeksFrom(draft, saved);
  const keys = from.map((week, index) => {
    if (week === null) return `new-${index}`;
    return from.indexOf(week) === index ? `${week}` : `${week}${COPY}${index}`;
  });
  return withWeekKeys(draft, keys);
}
