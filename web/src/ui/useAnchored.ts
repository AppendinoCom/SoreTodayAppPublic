import { useEffect, useLayoutEffect, useRef, useState } from 'react';

const EDGE = 8;

export interface Place {
  left: number;
  top: number;
  /** What the window leaves it; the rest of a longer list scrolls. */
  maxHeight: number;
}

type Box = Pick<DOMRect, 'left' | 'right' | 'top' | 'bottom' | 'width' | 'height'>;

/** Under the button and inside the window; above it when only there is the room, or more of it. */
export function placeAt(
  button: Box,
  list: Box,
  align: 'start' | 'end' = 'end',
  { innerWidth, innerHeight }: { innerWidth: number; innerHeight: number } = window,
): Place {
  const below = innerHeight - button.bottom - 4 - EDGE;
  const above = button.top - 4 - EDGE;
  const isBelow = list.height <= below || below >= above;
  const height = Math.min(list.height, isBelow ? below : above);
  const left = align === 'end' ? button.right - list.width : button.left;
  return {
    left: Math.max(EDGE, Math.min(left, innerWidth - list.width - EDGE)),
    top: isBelow ? button.bottom + 4 : button.top - 4 - height,
    maxHeight: isBelow ? below : above,
  };
}

/** A panel placed by the button that opened it; a press or a scroll elsewhere closes it. */
export function useAnchored<T extends HTMLElement>(
  anchor: HTMLElement,
  onClose: () => void,
  align?: 'start' | 'end',
) {
  const panel = useRef<T>(null);
  const [place, setPlace] = useState<Place | null>(null);
  useLayoutEffect(() => {
    if (!panel.current) return;
    const [button, list] = [anchor, panel.current].map((each) => each.getBoundingClientRect());
    setPlace(placeAt(button!, list!, align));
  }, [anchor, align]);
  useEffect(() => {
    const outside = (event: Event) => {
      const target = event.target as Node;
      // The button closes it itself.
      if (!panel.current?.contains(target) && !anchor.contains(target)) onClose();
    };
    document.addEventListener('pointerdown', outside, true);
    window.addEventListener('scroll', outside, true);
    return () => {
      document.removeEventListener('pointerdown', outside, true);
      window.removeEventListener('scroll', outside, true);
    };
  }, [anchor, onClose]);
  return { panel, place };
}
