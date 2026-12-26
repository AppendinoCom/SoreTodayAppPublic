import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type FocusEvent,
  type KeyboardEvent,
  type MouseEvent,
  type PointerEvent,
  type RefObject,
} from 'react';
import { placeTip, type Spot } from './placeTip';
import { stepPoint } from './scale';

export type { Spot } from './placeTip';

export interface ReadingOptions {
  /** The element that holds the marks. */
  box: RefObject<HTMLElement | null>;
  count: number;
  /** The mark under a point of the window; null between them. */
  markAt: (spot: Spot) => number | null;
  /** Where a mark is in the window: the box goes there when the keyboard reads it. */
  spotOf: (index: number) => Spot;
  /** Opens what is behind a mark; `canPick` says which marks have something. */
  onPick?: ((index: number) => void) | undefined;
  canPick?: ((index: number) => boolean) | undefined;
  /** The mark a key leads to; the arrows left and right by default. */
  step?: (key: string, now: number | null, count: number) => number | undefined;
  /** The mark the keyboard begins at; the last one by default. */
  start?: number | undefined;
}

type Source = 'mouse' | 'touch' | 'keys';

/** What the last event read with, and whether a tap may open the mark: the second one does. */
interface Hand {
  source: Source;
  spot: Spot;
  isArmed: boolean;
}

const spotAt = ({ clientX, clientY }: { clientX: number; clientY: number }): Spot => ({
  x: clientX,
  y: clientY,
});

/**
 * Reads the marks of a chart, the same for every chart: the pointer reads the mark it is on, a
 * first tap reads and a second one opens, the arrows move from mark to mark and Enter opens.
 * `ReadingTip` shows the value beside the pointer, or beside the mark the arrows are on.
 */
export function useReading(options: ReadingOptions) {
  const { count, markAt, onPick, canPick, step = stepPoint } = options;
  const [active, setActive] = useState<number | null>(null);
  const tip = useRef<HTMLDivElement>(null);
  const hand = useRef<Hand>({ source: 'mouse', spot: { x: 0, y: 0 }, isArmed: true });
  const shown = active !== null && active < count ? active : null;
  const isOpening = shown !== null && onPick !== undefined && (canPick?.(shown) ?? true);

  const place = usePlacing(options, shown, setActive, tip, hand);

  const read = (event: PointerEvent) => {
    const isTouch = event.pointerType === 'touch';
    const next = markAt(spotAt(event));
    hand.current.source = isTouch ? 'touch' : 'mouse';
    hand.current.spot = spotAt(event);
    if (event.type === 'pointerdown') hand.current.isArmed = !isTouch || next === shown;
    if (next === active) place();
    else setActive(next);
  };
  const readByKeys = (next: number | null) => {
    hand.current.source = 'keys';
    if (next === active) place();
    setActive(next);
  };
  const handlers = {
    onPointerMove: read,
    onPointerDown: read,
    // A finger that is lifted leaves too; its value stays until the next tap elsewhere.
    onPointerLeave: (event: PointerEvent) => event.pointerType !== 'touch' && setActive(null),
    onFocus: (event: FocusEvent) => {
      if (event.target === event.currentTarget && event.target.matches(':focus-visible'))
        readByKeys(shown ?? options.start ?? count - 1);
    },
    onBlur: () => setActive(null),
    onKeyDown: (event: KeyboardEvent) => {
      if (event.key === 'Escape') return setActive(null);
      if (event.key === 'Enter') return isOpening ? onPick(shown) : undefined;
      const next = step(event.key, shown, count);
      if (next === undefined) return undefined;
      event.preventDefault();
      return readByKeys(next);
    },
    onClick: (event: MouseEvent) => {
      if (!hand.current.isArmed) {
        // Inside a link the first tap must not open it yet.
        event.preventDefault();
        event.stopPropagation();
      } else if (isOpening) {
        event.preventDefault();
        event.stopPropagation();
        onPick(shown);
      }
    },
  };
  return { active: shown, isOpening, handlers, tip, readByKeys };
}

export type Reading = ReturnType<typeof useReading>;

/** Keeps the box beside what is read, and closes it when the page moves or is used elsewhere. */
function usePlacing(
  options: ReadingOptions,
  shown: number | null,
  setActive: (index: number | null) => void,
  tip: RefObject<HTMLDivElement | null>,
  hand: RefObject<Hand>,
) {
  const { box } = options;
  const latest = useRef(options);
  const place = () => {
    const node = tip.current;
    const frame = box.current;
    if (!node || !frame || shown === null) return;
    const { source, spot } = hand.current;
    const { left, top } = placeTip(
      source === 'keys' ? latest.current.spotOf(shown) : spot,
      { width: node.offsetWidth, height: node.offsetHeight },
      frame.getBoundingClientRect(),
      { width: document.documentElement.clientWidth, height: window.innerHeight },
      source === 'touch',
    );
    node.style.left = `${left}px`;
    node.style.top = `${top}px`;
  };
  const placed = useRef(place);
  // Its size follows the value, so it is placed again after every change.
  useLayoutEffect(() => {
    latest.current = options;
    placed.current = place;
    place();
  });
  const isShown = shown !== null;
  useEffect(() => {
    if (!isShown) return undefined;
    const elsewhere = (event: Event) => {
      if (!box.current?.contains(event.target as Node)) setActive(null);
    };
    const moved = () => (hand.current.source === 'keys' ? placed.current() : setActive(null));
    document.addEventListener('pointerdown', elsewhere, true);
    window.addEventListener('scroll', moved, { capture: true, passive: true });
    return () => {
      document.removeEventListener('pointerdown', elsewhere, true);
      window.removeEventListener('scroll', moved, { capture: true });
    };
  }, [isShown, box, hand, setActive]);
  return place;
}

/** The index a mark carries as `data-mark`, under a point of the window. */
export function markUnder(box: HTMLElement | null, { x, y }: Spot): number | null {
  const mark = document.elementFromPoint(x, y)?.closest('[data-mark]');
  return mark && box?.contains(mark) ? Number(mark.getAttribute('data-mark')) : null;
}

/** The middle of the mark with this index. */
export function markSpot(box: HTMLElement | null, index: number): Spot {
  const rect = (box?.querySelector(`[data-mark="${index}"]`) ?? box)?.getBoundingClientRect();
  return rect ? { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 } : { x: 0, y: 0 };
}
