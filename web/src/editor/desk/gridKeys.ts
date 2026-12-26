import type { KeyboardEvent } from 'react';

/** The row and column of a cell of the table that can be typed into. */
export interface CellPlace {
  row: number;
  column: number;
}

export const cellName = ({ row, column }: CellPlace): string => `${row}:${column}`;

interface Caret {
  start: number;
  end: number;
  length: number;
}

/**
 * The cell an arrow key leads to; null leaves the key to the field. Up and down always change the
 * row. Left and right change the column from the edge of the text, or while all of it is selected
 * and nothing is being typed, as right after coming to the cell.
 */
export function nextCell(
  at: CellPlace,
  key: string,
  caret: Caret,
  size: { rows: number; columns: number },
  typing: boolean,
): CellPlace | null {
  const whole = !typing && caret.start === 0 && caret.end === caret.length;
  const atStart = whole || (caret.start === 0 && caret.end === 0);
  const atEnd = whole || (caret.start === caret.length && caret.end === caret.length);
  const by = {
    ArrowUp: [-1, 0],
    ArrowDown: [1, 0],
    Enter: [1, 0],
    ArrowLeft: atStart ? [0, -1] : undefined,
    ArrowRight: atEnd ? [0, 1] : undefined,
  }[key];
  if (by === undefined) return null;
  const next = { row: at.row + by[0]!, column: at.column + by[1]! };
  const inside =
    next.row >= 0 && next.row < size.rows && next.column >= 0 && next.column < size.columns;
  return inside ? next : null;
}

/** Moves the focus over the cells (`data-cell`) of the table the key was pressed in. */
export function moveOverCells(
  event: KeyboardEvent<HTMLTableElement>,
  size: { rows: number; columns: number },
): void {
  const field = event.target;
  if (!(field instanceof HTMLInputElement) || !field.dataset.cell) return;
  if (event.metaKey || event.ctrlKey || event.altKey || event.shiftKey) return;
  const [row = 0, column = 0] = field.dataset.cell.split(':').map(Number);
  const caret = {
    start: field.selectionStart ?? 0,
    end: field.selectionEnd ?? 0,
    length: field.value.length,
  };
  const typing = field.dataset.typing !== undefined;
  const next = nextCell({ row, column }, event.key, caret, size, typing);
  if (next === null) return;
  event.preventDefault();
  event.currentTarget.querySelector<HTMLInputElement>(`[data-cell="${cellName(next)}"]`)?.focus();
}
