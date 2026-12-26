import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { repRecords } from '../../engine/stats/rep-records.js';

interface FixtureSet {
  type: string;
  weight?: number;
  reps?: number;
}

interface Fixture {
  cases: {
    name: string;
    maxReps: number;
    sessions: { workoutId: string; startedAt: string; sets: FixtureSet[] }[];
    expected: { reps: number; weight: number; setReps: number; workoutId: string }[];
  }[];
}

const fixture = JSON.parse(
  readFileSync(new URL('../../../../fixtures/rep-records.json', import.meta.url), 'utf8'),
) as Fixture;

describe('rep records, the same cases as the app', () => {
  for (const testCase of fixture.cases) {
    it(testCase.name, () => {
      const sessions = testCase.sessions.map((session) => ({
        ...session,
        sets: session.sets.map((set) => ({
          type: set.type,
          weight: set.weight ?? null,
          weightText: null,
          reps: set.reps ?? null,
          seconds: null,
          meters: null,
        })),
      }));
      const found = repRecords(sessions, testCase.maxReps).map(
        ({ reps, weight, setReps, workoutId }) => ({ reps, weight, setReps, workoutId }),
      );
      expect(found).toEqual(testCase.expected);
    });
  }
});
