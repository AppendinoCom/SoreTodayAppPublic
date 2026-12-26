import type { BodyMeasurementTrend, MeasureSeries } from '../api/types';

/** Which circumference goes around which muscles: the only direct word on their size. */

const AROUND: Readonly<Record<string, readonly string[]>> = {
  neck: ['Neck'],
  shoulders: ['Front Delts', 'Side Delts', 'Rear Delts'],
  chest: ['Chest'],
  hips: ['Glutes'],
  biceps_left: ['Biceps', 'Triceps'],
  biceps_right: ['Biceps', 'Triceps'],
  forearm_left: ['Forearms'],
  forearm_right: ['Forearms'],
  thigh_left: ['Quads', 'Hamstrings', 'Adductors'],
  thigh_right: ['Quads', 'Hamstrings', 'Adductors'],
  calf_left: ['Calves'],
  calf_right: ['Calves'],
};

export interface Girth {
  kind: MeasureSeries['kind'];
  /** Centimetres over the period, and since when. */
  change: number;
  since: string;
}

export type Girths = ReadonlyMap<string, readonly Girth[]>;

/** The circumferences measured in the period, by the muscles they go around. */
export function girthsOf(trend: Pick<BodyMeasurementTrend, 'series'> | undefined): Girths {
  const girths = new Map<string, Girth[]>();
  for (const { kind, over_period: change } of trend?.series ?? []) {
    if (change === null) continue;
    for (const muscle of AROUND[kind] ?? [])
      girths.set(muscle, [...(girths.get(muscle) ?? []), { kind, ...change }]);
  }
  return girths;
}

/** A tape lands about this far from where it was last time, so less is no change. */
const TAPE_ERROR_CM = 0.5;

/** Whether a muscle's circumference grew, the mean of both sides where both were measured. */
export function girthState(girths: readonly Girth[] | undefined): 'more' | 'same' | 'less' | null {
  if (girths === undefined || girths.length === 0) return null;
  const change = girths.reduce((sum, girth) => sum + girth.change, 0) / girths.length;
  if (Math.abs(change) < TAPE_ERROR_CM) return 'same';
  return change > 0 ? 'more' : 'less';
}
