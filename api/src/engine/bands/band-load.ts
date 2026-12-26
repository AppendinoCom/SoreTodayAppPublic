import type { BandRole } from './band-role.js';
import { bandPull, NO_BAND } from './gym-bands.js';

/**
 * The load of a set picked on a band ladder, kilograms (the app's `estimatedBandLoadKg`): an
 * estimate from the middle of what the gym's band pulls. A band that helps takes its pull off the
 * body; one that is the load is its own pull. Null whenever a number it needs is not known.
 */
export function estimatedBandLoad(set: {
  role: BandRole | null;
  label: string | null;
  /** The gym's weights and bands as it stores them. */
  weights: unknown;
  bodyweight: number | null;
}): number | null {
  const { role, label, weights, bodyweight } = set;
  if (label === null || role === null || role === 'addedToWeight') return null;
  const assists = role === 'assistance';
  if (assists && label.trim().toLowerCase() === NO_BAND.toLowerCase()) return bodyweight;
  const pull = bandPull(label, weights);
  if (pull === null || !assists) return pull;
  return bodyweight === null ? null : Math.max(0, bodyweight - pull);
}
