import { useEffect, useRef, type ReactNode, type RefObject } from 'react';
import { cn } from '../cn';
import type { Opens } from './ChartParts';
import { ReadingTip } from './ReadingTip';
import { canOpen, useOpen } from './useOpen';
import { useReading, type Reading } from './useReading';

/** The link or button a mark lies in: of its table row, or around it. */
const openerOf = (node: HTMLElement | null) =>
  node?.closest<HTMLElement>('a, button') ??
  node?.closest('tr')?.querySelector<HTMLElement>('a, button') ??
  null;

/** Reads the bar while the keyboard is on the row it belongs to. */
function useRowFocus(box: RefObject<HTMLElement | null>, { readByKeys }: Reading) {
  const read = useRef(readByKeys);
  useEffect(() => {
    read.current = readByKeys;
  });
  useEffect(() => {
    const opener = openerOf(box.current);
    if (!opener) return undefined;
    const enter = () => opener.matches(':focus-visible') && read.current(0);
    const leave = () => read.current(null);
    opener.addEventListener('focus', enter);
    opener.addEventListener('blur', leave);
    return () => {
      opener.removeEventListener('focus', enter);
      opener.removeEventListener('blur', leave);
    };
  }, [box]);
}

/**
 * Something in a table row or a link with a box of its own: it reads as one mark, also while the
 * keyboard is on its row. Without a way of its own the click stays the row's.
 */
export function RowMark({
  tip,
  opens,
  /** Where along its width the keyboard puts the box, 0 to 1. */
  at = 1,
  className,
  children,
}: {
  tip: ReactNode;
  opens?: Opens | undefined;
  at?: number;
  className?: string | undefined;
  children: (isRead: boolean) => ReactNode;
}) {
  const box = useRef<HTMLSpanElement>(null);
  const open = useOpen();
  const reading = useReading({
    box,
    count: 1,
    markAt: () => 0,
    spotOf: () => {
      const { left, width, bottom } = box.current?.getBoundingClientRect() ?? new DOMRect();
      return { x: left + at * width, y: bottom };
    },
    canPick: () => canOpen(opens),
    onPick: () => open(opens),
  });
  useRowFocus(box, reading);
  return (
    <span
      ref={box}
      className={cn('chart-small', className)}
      {...reading.handlers}
      style={opens ? { cursor: 'pointer' } : undefined}
    >
      {children(reading.active !== null)}
      <ReadingTip reading={reading}>{tip}</ReadingTip>
    </span>
  );
}
