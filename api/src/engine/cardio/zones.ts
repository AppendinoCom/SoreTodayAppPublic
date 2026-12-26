/** Heart-rate zones 1 to 5 (the app's `heart_zones.dart` and `target_range.dart`). */

/** The synced setting with the lifter's own zones: the lowest bpm of zones 2 to 5, `133,146,159,172`. */
export type ZoneBounds = [number, number, number, number];

/** The bounds of a stored text; null when it is not four rising numbers. */
export function parseZones(text: unknown): ZoneBounds | null {
  if (typeof text !== 'string') return null;
  const parts = text.split(',').map((part) => part.trim());
  if (parts.length !== 4 || parts.some((part) => !/^\d+$/.test(part))) return null;
  const bounds = parts.map(Number);
  const rising = bounds.every((bound, i) => i === 0 || bound > (bounds[i - 1] as number));
  return rising ? (bounds as ZoneBounds) : null;
}

export const formatZones = (bounds: readonly number[]): string => bounds.join(',');
