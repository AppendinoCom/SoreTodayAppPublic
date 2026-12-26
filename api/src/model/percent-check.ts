import type { z } from 'zod';
import { isPercentLabel } from '../engine/loads/percent-target.js';

/**
 * Refuses planned percentages a plan cannot have, for what is written through REST. Synced
 * documents are kept as they come: a reader takes a percentage it does not understand for none.
 */

type Path = readonly (string | number)[];

const SET_LISTS: ReadonlySet<string> = new Set(['warmups', 'sets', 'extensions']);
const MAX_ID = 200;

const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

const isAbsent = (value: unknown): boolean => value === undefined || value === null;

const badSet = (set: unknown, path: Path): Path[] =>
  isRecord(set) && !isAbsent(set['percent']) && !isPercentLabel(set['percent'])
    ? [[...path, 'percent']]
    : [];

/** A lasting edit of the sets of later weeks: the new value of a field, or a set added. */
function badEdit(edit: unknown, path: Path): Path[] {
  if (!isRecord(edit)) return [];
  const isPercent = edit['field'] === 'percent' && !isAbsent(edit['to']);
  return [
    ...(isPercent && !isPercentLabel(edit['to']) ? [[...path, 'to']] : []),
    ...badSet(edit['set'], [...path, 'set']),
  ];
}

const isExerciseId = (value: unknown): boolean =>
  typeof value === 'string' && value.length > 0 && value.length <= MAX_ID;

/** Where a slot, a routine, a program or a patch of its weeks has a percentage nobody can read. */
function badPercents(value: unknown, path: Path): Path[] {
  if (Array.isArray(value))
    return value.flatMap((each, index) => badPercents(each, [...path, index]));
  if (!isRecord(value)) return [];
  return Object.entries(value).flatMap(([key, part]) => {
    const at = [...path, key];
    if (SET_LISTS.has(key) && Array.isArray(part))
      return part.flatMap((set, index) => badSet(set, [...at, index]));
    if (key === 'setEdits' && Array.isArray(part))
      return part.flatMap((edit, index) => badEdit(edit, [...at, index]));
    if (key === 'percentOf') return isAbsent(part) || isExerciseId(part) ? [] : [at];
    return badPercents(part, at);
  });
}

const MESSAGES = {
  percent: 'A percentage of the one-rep max is written "75" or, for a range, "75-80"',
  percentOf: 'percentOf is the id of an exercise',
};

/** For `superRefine` of a request body. */
export function checkPercents(body: unknown, context: z.core.$RefinementCtx): void {
  for (const path of badPercents(body, []))
    context.addIssue({
      code: 'custom',
      path: [...path],
      message: path.at(-1) === 'percentOf' ? MESSAGES.percentOf : MESSAGES.percent,
    });
}
