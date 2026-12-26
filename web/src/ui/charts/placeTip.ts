/** Where the value box of a chart goes: beside the pointer, never cut off. All in window pixels. */

export interface Spot {
  x: number;
  y: number;
}

export interface Size {
  width: number;
  height: number;
}

export interface Bounds {
  left: number;
  top: number;
  right: number;
  bottom: number;
}

/** From the pointer to the box. */
const GAP = 14;
/** The box stays this far from the edge of the window. */
const EDGE = 8;

/** `wanted` kept so that `length` from it fits between `from` and `to`. */
const within = (wanted: number, length: number, from: number, to: number) =>
  Math.max(from + EDGE, Math.min(wanted, to - EDGE - length));

/**
 * To the right of `spot` and under it; over to the left where the chart ends, or above where the
 * window does. A chart too narrow for the box on either side is flipped at the window's edge
 * instead. `isAbove` puts it over a finger, which would cover it.
 */
export function placeTip(
  spot: Spot,
  size: Size,
  chart: Bounds,
  view: Size,
  isAbove = false,
): { left: number; top: number } {
  const needed = size.width + GAP;
  const isWide = chart.right - chart.left >= 2 * needed;
  const end = isWide ? Math.min(chart.right, view.width) : view.width;
  const isLeft = spot.x + needed > end && spot.x - needed >= 0;
  const below = spot.y + GAP;
  const above = spot.y - GAP - size.height;
  const isOver = isAbove ? above >= 0 : below + size.height > view.height - EDGE;
  return {
    left: within(isLeft ? spot.x - needed : spot.x + GAP, size.width, 0, view.width),
    top: within(isOver ? above : below, size.height, 0, view.height),
  };
}
