import { useState, type DragEvent } from 'react';
import { overUpperHalf } from '../../ui/dropPlace';
import { routineSlots } from '../routine';
import { placeBetweenBlocks, supersetOf } from '../supersets';
import { dropSlot, dropSuperset } from './deskActions';
import { useDesk } from './useDesk';

type Edge = 'before' | 'after';

/** The line a dropped row would be put on. */
export const DROP_EDGE: Record<Edge, string> = {
  before: 'shadow-[inset_0_2px_0_var(--ac)]',
  after: 'shadow-[inset_0_-2px_0_var(--ac)]',
};

/**
 * What can be dropped on the row of an exercise: another exercise, which joins a superset between
 * two of its own, or a whole superset, which goes to the nearer end of one. Over the heading of a
 * superset (`isHeading`) everything goes before it.
 */
export function useRowDrop(slotId: string, isHeading = false) {
  const desk = useDesk();
  const { drag, setDrag } = desk;
  const [edge, setEdge] = useState<Edge | null>(null);
  const isWhole = drag?.kind === 'superset';
  const moved =
    drag?.kind === 'slot' ? [drag.slotId] : isWhole ? membersOf(desk.day, drag.slotId) : null;
  const fits = moved !== null && (!moved.includes(slotId) || (isHeading && !isWhole));
  const isBefore = (event: DragEvent<HTMLElement>) => isHeading || overUpperHalf(event);
  return {
    edge,
    handlers: {
      onDragOver: (event: DragEvent<HTMLTableRowElement>) => {
        if (!fits) return;
        event.preventDefault();
        setEdge(isBefore(event) ? 'before' : 'after');
      },
      onDragLeave: () => setEdge(null),
      onDrop: (event: DragEvent<HTMLTableRowElement>) => {
        setEdge(null);
        if (!fits || moved === null) return;
        event.preventDefault();
        const ids = routineSlots(desk.day).map((entry) => entry.id);
        const at = ids.indexOf(slotId) + (isBefore(event) ? 0 : 1);
        if (isWhole) dropSuperset(desk, moved[0]!, ids.slice(placeBetweenBlocks(desk.day, at)));
        else dropSlot(desk, moved[0]!, ids.slice(at));
        setDrag(null);
      },
    },
  };
}

const membersOf = (day: Parameters<typeof supersetOf>[0], slotId: string): string[] =>
  supersetOf(day, slotId).map((slot) => slot.id);
