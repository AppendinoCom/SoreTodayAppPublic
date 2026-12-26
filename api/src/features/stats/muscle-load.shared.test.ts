import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import {
  loadState,
  MAJOR_MUSCLES,
  MINOR_MUSCLES,
  standardFor,
  weeklyRange,
  type LoadState,
  type SetRange,
  type TrainingAim,
} from '../../engine/stats/muscle-load.js';

/** The cases the app's test reads too: the app is the reference. */
const fixture = JSON.parse(
  readFileSync(new URL('../../../../fixtures/weekly-set-ranges.json', import.meta.url), 'utf8'),
) as {
  major: string[];
  minor: string[];
  standards: (TrainingAim & { major: SetRange; minor: SetRange; holdsBackBelow: number })[];
  cases: (TrainingAim & { muscle: string; sets: number; state: LoadState })[];
};

describe("the app's weekly ranges", () => {
  it('are for the same muscles', () => {
    expect(MAJOR_MUSCLES).toEqual(fixture.major);
    expect(MINOR_MUSCLES).toEqual(fixture.minor);
  });

  it.each(fixture.standards)('$goal, $level', ({ major, minor, holdsBackBelow, ...aim }) => {
    for (const muscle of fixture.major) expect(weeklyRange(muscle, aim), muscle).toEqual(major);
    for (const muscle of fixture.minor) expect(weeklyRange(muscle, aim), muscle).toEqual(minor);
    expect(standardFor(aim).holdsBackBelow).toBe(holdsBackBelow);
  });

  it.each(fixture.cases)(
    '$sets sets of $muscle for $goal, $level: $state',
    ({ muscle, sets, state, ...aim }) => {
      expect(loadState(muscle, sets, aim)).toBe(state);
    },
  );
});
