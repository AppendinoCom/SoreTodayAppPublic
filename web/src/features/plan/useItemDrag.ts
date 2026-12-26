import { useState, type DragEvent } from 'react';
import type { WeekPlan, WeekPlanItem } from '../../api/types';

/**
 * Dragging an item of the week onto another day: `item` goes on what is dragged, `day` on what it
 * is dropped on and `over` is the day it would go to. The menu of the item does the same by keys.
 */
export function useItemDrag(week: WeekPlan, move: (id: string, to: string) => void) {
  const [dragged, setDragged] = useState<WeekPlanItem | null>(null);
  const [over, setOver] = useState<string | null>(null);
  const end = () => {
    setDragged(null);
    setOver(null);
  };
  const takes = (day: string) => dragged !== null && day !== dragged.day && day >= week.today;
  return {
    over,
    item: (item: WeekPlanItem) =>
      item.can_move
        ? {
            draggable: true,
            onDragStart: (event: DragEvent<HTMLElement>) => {
              event.dataTransfer.effectAllowed = 'move';
              event.dataTransfer.setData('text/plain', item.id);
              setDragged(item);
            },
            onDragEnd: end,
          }
        : {},
    day: (day: string) => ({
      onDragOver: (event: DragEvent<HTMLElement>) => {
        if (!takes(day)) return;
        event.preventDefault();
        setOver(day);
      },
      onDragLeave: (event: DragEvent<HTMLElement>) => {
        if (!event.currentTarget.contains(event.relatedTarget as Node | null)) setOver(null);
      },
      onDrop: (event: DragEvent<HTMLElement>) => {
        event.preventDefault();
        if (dragged && takes(day)) move(dragged.id, day);
        end();
      },
    }),
  };
}

export type ItemDrag = ReturnType<typeof useItemDrag>;
