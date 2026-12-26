import { useState, type DragEvent, type HTMLAttributes } from 'react';
import { beginDrag, overUpperHalf } from '../../ui/dropPlace';
import {
  droppedOnHeading,
  droppedOnRoutine,
  type Dragged,
  type DropEdge,
  type ShelfOrder,
} from './shelfOrder';

type DropProps = Pick<
  HTMLAttributes<HTMLElement>,
  'onDragOver' | 'onDragLeave' | 'onDrop' | 'className'
>;

const LINES: Record<DropEdge, string> = {
  before: 'shadow-[inset_0_2px_0_var(--ac)]',
  after: 'shadow-[inset_0_-2px_0_var(--ac)]',
  into: 'bg-acl',
};

const half = (event: DragEvent<HTMLElement>): DropEdge =>
  overUpperHalf(event) ? 'before' : 'after';

/**
 * Dragging routines and folders by their grips, as in the app: a routine takes the place it is
 * dropped at, also in another folder; a folder goes among the folders with its routines.
 */
export function useShelfDrag(order: ShelfOrder, onArrange: (order: ShelfOrder) => void) {
  const [dragged, setDragged] = useState<Dragged | null>(null);
  /** The row or heading under the pointer and where by it the dragged one would go. */
  const [over, setOver] = useState<{ key: string; edge: DropEdge } | null>(null);
  const end = () => {
    setDragged(null);
    setOver(null);
  };
  const target = (
    key: string,
    edgeOf: (event: DragEvent<HTMLElement>, dragged: Dragged) => DropEdge | null,
    dropped: (dragged: Dragged, edge: DropEdge) => ShelfOrder,
  ): DropProps => ({
    onDragOver: (event) => {
      const edge = dragged && edgeOf(event, dragged);
      if (edge === null) return;
      event.preventDefault();
      if (over?.key !== key || over.edge !== edge) setOver({ key, edge });
    },
    onDragLeave: () => setOver((now) => (now?.key === key ? null : now)),
    onDrop: (event) => {
      const edge = dragged && edgeOf(event, dragged);
      if (dragged === null || edge === null) return;
      event.preventDefault();
      end();
      const next = dropped(dragged, edge);
      if (next !== order) onArrange(next);
    },
    ...(over?.key === key && { className: LINES[over.edge] }),
  });
  return {
    grip: (what: Dragged, name: string) => ({
      draggable: true,
      onDragStart: (event: DragEvent<HTMLElement>) => {
        beginDrag(event, name);
        setDragged(what);
      },
      onDragEnd: end,
    }),
    onRoutine: (id: string, folderId: string | null) =>
      target(
        `routine ${id}`,
        (event, { kind }) => (kind === 'routine' ? half(event) : null),
        (what, edge) => droppedOnRoutine(order, what, id, folderId, edge),
      ),
    onHeading: (folderId: string | null) =>
      target(
        `heading ${folderId ?? ''}`,
        (event, { kind }) => (kind === 'routine' ? 'into' : folderId === null ? null : half(event)),
        (what, edge) => droppedOnHeading(order, what, folderId, edge),
      ),
  };
}

export type ShelfDrag = ReturnType<typeof useShelfDrag>;
