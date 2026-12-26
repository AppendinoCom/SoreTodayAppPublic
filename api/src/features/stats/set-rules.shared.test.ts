import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { estimateOneRepMax } from '../../engine/stats/one-rep-max.js';
import { isWorkSet, setCredit, setVolume } from '../../engine/stats/sets.js';

/** The cases the app's set rules test reads too (`fixtures/set-rules.json`); the app is the reference. */
interface SetRuleCase {
  name: string;
  set: {
    type: string;
    weight?: number;
    weightText?: string;
    reps?: number;
    seconds?: number;
    meters?: number;
  };
  workSet: boolean;
  credit: number;
  volume: number;
  oneRepMax: number | null;
}

const { cases } = JSON.parse(
  readFileSync(new URL('../../../../fixtures/set-rules.json', import.meta.url), 'utf8'),
) as { cases: SetRuleCase[] };

const rounded = (value: number | null) => (value === null ? null : Math.round(value * 100) / 100);

describe('set rules on the shared cases', () => {
  it.each(cases)('$name', (testCase) => {
    const set = {
      type: testCase.set.type,
      weight: testCase.set.weight ?? null,
      weightText: testCase.set.weightText ?? null,
      reps: testCase.set.reps ?? null,
      seconds: testCase.set.seconds ?? null,
      meters: testCase.set.meters ?? null,
    };
    expect(isWorkSet(set)).toBe(testCase.workSet);
    expect(setCredit(set)).toBe(testCase.credit);
    expect(setVolume(set)).toBe(testCase.volume);
    expect(rounded(estimateOneRepMax(set.weight, set.reps))).toBe(testCase.oneRepMax);
  });
});
