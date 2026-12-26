/**
 * What a cardio set was done at besides its time and distance, in the shape a logged set stores
 * it (the app's `CardioMetrics`). Fields a watch or a newer app wrote stay as they are.
 */
export interface CardioMetrics {
  /** Treadmill grade in percent. */
  incline?: number;
  /** Resistance, damper or level of a machine. */
  level?: number;
  /** Steps, revolutions or strokes per minute. */
  cadence?: number;
  /** Average heart rate. */
  hr?: number;
  kcal?: number;
  /** Metres climbed. */
  elev?: number;
  /** The pool's length in metres. */
  pool?: number;
  laps?: number;
  stroke?: string;
  /** How hard it felt, 1 to 10. */
  effort?: number;
  /** Seconds in heart-rate zones 1 to 5. */
  zones?: number[];
  [key: string]: unknown;
}

/** The totals of a session: entered once, they go on its last set alone. */
const TOTALS = ['kcal', 'elev', 'laps'] as const;

/** What each of `count` sets takes of details entered for a whole session. */
export function spreadOverSession(metrics: CardioMetrics, count: number): CardioMetrics[] {
  return Array.from({ length: count }, (_, i) => {
    const own: CardioMetrics = { ...metrics };
    if (i < count - 1) for (const key of TOTALS) delete own[key];
    return own;
  });
}

/** Details laid over those a set has: a value given wins, one left out stays; null when empty. */
export function mergeMetrics(
  old: CardioMetrics | null,
  given: CardioMetrics,
): CardioMetrics | null {
  const merged: CardioMetrics = { ...old };
  for (const [key, value] of Object.entries(given)) {
    if (value !== undefined && value !== null) merged[key] = value;
  }
  return Object.keys(merged).length === 0 ? null : merged;
}

/** Details as one set is corrected to: laid over those it has, a null takes its field off. */
export function correctMetrics(
  old: CardioMetrics | null,
  given: Readonly<Record<string, unknown>>,
): CardioMetrics | null {
  const kept: CardioMetrics = { ...old };
  for (const [key, value] of Object.entries(given)) if (value === null) delete kept[key];
  return mergeMetrics(kept, given as CardioMetrics);
}

/** The distance the lengths of a pool make, in metres; null unless both are known. */
export function swumMeters(metrics: CardioMetrics | null): number | null {
  const { pool = 0, laps = 0 } = metrics ?? {};
  return pool > 0 && laps > 0 ? pool * laps : null;
}
