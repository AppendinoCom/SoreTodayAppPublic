import type { TypedSet } from '../../../live/outbox/typedSets';

/** Moving between the fields of the sets with the keyboard. */

type FieldId = keyof TypedSet;

const ROW = 'data-set-row';
const FIELD = 'data-set-field';

/** What marks a field for the keyboard. */
export const fieldMarks = (row: string, field: FieldId) => ({ [ROW]: row, [FIELD]: field });

type Field = HTMLInputElement | HTMLSelectElement;

function focus(field: Field | undefined): boolean {
  if (!field) return false;
  field.focus();
  if (field instanceof HTMLInputElement) field.select();
  field.scrollIntoView({ block: 'nearest' });
  return true;
}

const fields = (selector: string): Field[] => [
  ...document.querySelectorAll<Field>(`[${ROW}]${selector}`),
];

/** To the first field of a set. */
export const focusSet = (row: string): boolean => focus(fields(`[${ROW}="${CSS.escape(row)}"]`)[0]);

/** To the same field of the set above or below, over the edges of the exercises too. */
export function focusBeside(from: Element, step: 1 | -1): boolean {
  const column = from.getAttribute(FIELD);
  const row = from.getAttribute(ROW);
  const rows = [...new Set(fields('').map((field) => field.getAttribute(ROW)))];
  const beside = rows[rows.indexOf(row) + step];
  if (beside == null) return false;
  const there = fields(`[${ROW}="${CSS.escape(beside)}"]`);
  return focus(there.find((field) => field.getAttribute(FIELD) === column) ?? there[0]);
}
