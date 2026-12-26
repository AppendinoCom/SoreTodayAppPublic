import { regionOf, type Region } from './muscles.js';
import { READY_FRESHNESS, type MuscleRecovery } from './recovery.js';

/**
 * How the legs, the pushing and the pulling muscles stand (the app's `partRecovery` in
 * `week_strip.dart`). Pinned by `fixtures/muscle-recovery.json`.
 */

export const BODY_PARTS = ['legs', 'push', 'pull'] as const;
export type BodyPart = (typeof BODY_PARTS)[number];

const REGIONS_OF: Readonly<Record<BodyPart, readonly Region[]>> = {
  legs: ['legs'],
  push: ['chest', 'shoulders'],
  pull: ['back', 'arms'],
};

export interface PartRecovery {
  part: BodyPart;
  /** 0 (just trained hard) to 1 (fresh): the mean of its regions, each the mean of its muscles. */
  freshness: number;
  /** When its last tired muscle is fresh again; null when none is tired. */
  readyAt: string | null;
}

const mean = (values: readonly number[]): number =>
  values.length === 0 ? 1 : values.reduce((sum, value) => sum + value, 0) / values.length;

export function partRecovery(muscles: readonly MuscleRecovery[]): PartRecovery[] {
  const inRegion = (region: Region) => muscles.filter(({ muscle }) => regionOf(muscle) === region);
  return BODY_PARTS.map((part) => {
    const regions = REGIONS_OF[part].map(inRegion);
    const tired = regions
      .flat()
      .flatMap(({ freshness, readyAt }) =>
        freshness < READY_FRESHNESS && readyAt !== null ? [readyAt] : [],
      );
    return {
      part,
      freshness: mean(regions.map((own) => mean(own.map(({ freshness }) => freshness)))),
      readyAt: tired.sort().at(-1) ?? null,
    };
  });
}
