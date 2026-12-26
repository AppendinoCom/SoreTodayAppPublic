import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { workoutTotals } from '../../engine/stats/workout-totals.js';

interface Case {
  name: string;
  startedAt: string;
  completedAt: string | null;
  pausedSeconds: number;
  pausedAt: string | null;
  setsLoggedAt: string[];
  durationSeconds: number | null;
}

/** The cases the app's workoutDuration reads too (`fixtures/workout-duration.json`). */
const cases = (
  JSON.parse(
    readFileSync(new URL('../../../../fixtures/workout-duration.json', import.meta.url), 'utf8'),
  ) as { cases: Case[] }
).cases;

describe('workout duration shared with the app', () => {
  for (const c of cases) {
    it(c.name, () => {
      const sets = c.setsLoggedAt.map((loggedAt) => ({
        type: 'working',
        weight: null,
        weightText: null,
        reps: 5,
        seconds: null,
        meters: null,
        loggedAt,
      }));
      const totals = workoutTotals(c.startedAt, c.completedAt, [{ sets }], {
        pausedSeconds: c.pausedSeconds,
        pausedAt: c.pausedAt,
      });
      expect(totals.durationSeconds).toBe(c.durationSeconds);
    });
  }
});
