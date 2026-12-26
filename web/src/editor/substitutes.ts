import type { SlotDocument } from './model';
import type { SlotChange } from './slotPatches';

/** The alternatives an exercise has here: the plan's own list, else the exercise's usual ones. */
export const substitutesOf = (slot: SlotDocument, usual: readonly string[]): readonly string[] =>
  slot.subs ?? usual;

/** Sets the plan's own list; `null` goes back to the exercise's usual alternatives. */
export const withSubstitutes =
  (subs: readonly string[] | null): SlotChange =>
  (slot) => {
    const next: SlotDocument = { ...slot };
    if (subs === null) delete next.subs;
    else next.subs = [...new Set(subs)].filter((id) => id !== slot.exercise);
    return next;
  };

export function movedItem<T>(items: readonly T[], from: number, to: number): T[] {
  const next = [...items];
  if (from < 0 || from >= next.length || to < 0 || to >= next.length) return next;
  next.splice(to, 0, ...next.splice(from, 1));
  return next;
}
