import type { DragEvent } from 'react';

/** Whether the pointer is over the upper half of a row: what is dropped there goes before it. */
export function overUpperHalf(event: DragEvent<HTMLElement>): boolean {
  const box = event.currentTarget.getBoundingClientRect();
  return event.clientY < box.top + box.height / 2;
}

/** Where an item from place `from` ends up when dropped before or after the item at `over`. */
export function placeAfterDrop(from: number, over: number, before: boolean): number {
  const gap = before ? over : over + 1;
  return gap > from ? gap - 1 : gap;
}

/** Marks a drag as a move; Firefox starts one only when it carries something. */
export function beginDrag(event: DragEvent<HTMLElement>, text: string): void {
  event.dataTransfer.effectAllowed = 'move';
  event.dataTransfer.setData('text/plain', text);
}
