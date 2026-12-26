/**
 * Kinds of set the app knows, in the order a workout sheet shows them. Other values are kept as
 * they come, for newer apps.
 */
export const KNOWN_SET_TYPES = [
  'warmup',
  'working',
  'drop',
  'partial',
  'hold',
  'myoRep',
  'extension',
] as const;

/** Place of a set kind on a workout sheet; unknown kinds go last. */
export function setTypeOrder(type: string): number {
  const index = (KNOWN_SET_TYPES as readonly string[]).indexOf(type);
  return index === -1 ? KNOWN_SET_TYPES.length : index;
}
