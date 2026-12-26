import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { estimateDayMinutes } from '../../engine/plan/day-estimate.js';
import { workSetsOf } from '../../engine/plan/planned-sets.js';

/** The cases the app's `estimateDayMinutes` and `countWorkSets` are held to as well. */
const { cases } = JSON.parse(
  readFileSync(new URL('../../../../fixtures/day-estimate.json', import.meta.url), 'utf8'),
) as { cases: { name: string; slots: Record<string, unknown>[]; minutes: number; sets: number }[] };

describe('how long a day takes, the same as in the app', () => {
  it.each(cases)('$name', ({ slots, minutes, sets }) => {
    expect(estimateDayMinutes(slots)).toBe(minutes);
    expect(slots.flatMap(workSetsOf)).toHaveLength(sets);
  });
});
