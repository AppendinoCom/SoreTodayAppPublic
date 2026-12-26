import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { guideOf, type SessionGoal } from '../../engine/cardio/guide.js';

/** The app's reading of the same sessions: `app/test/domain/cardio/cardio_guide_shared_test.dart`. */
interface Cases {
  sessions: {
    name: string;
    sets: Record<string, unknown>[];
    run_walk: boolean;
    goal: null;
    rounds: ([number, number] | null)[];
    blocks: [number, number][];
    estimated: number[];
  }[];
  goals: { name: string; set: Record<string, unknown>; goal: SessionGoal | null }[];
}

const cases = JSON.parse(
  readFileSync(new URL('../../../../fixtures/cardio-guide.json', import.meta.url), 'utf8'),
) as Cases;

const pair = (place: { at: number; of: number } | null) => place && [place.at, place.of];

describe('a cardio session led part after part', () => {
  it.each(cases.sessions)('$name', ({ sets, run_walk, rounds, blocks, estimated }) => {
    const guide = guideOf(sets);
    expect(guide).toMatchObject({ run_walk, goal: null });
    expect(guide?.parts.map(({ round }) => pair(round))).toEqual(rounds);
    expect(guide?.parts.map(({ block }) => pair(block))).toEqual(blocks);
    expect(guide?.parts.map((part) => part.estimated_seconds)).toEqual(estimated);
  });

  it.each(cases.goals)('$name', ({ set, goal }) => {
    const guide = guideOf([set]);
    expect(guide?.goal ?? null).toEqual(goal);
    // Whatever it runs towards, only the lifter ends it.
    if (goal) expect(guide?.parts).toMatchObject([{ seconds: null, meters: null }]);
  });

  it('is none where a set was added by hand or is lifted', () => {
    const [{ sets }] = cases.sessions as [Cases['sessions'][number]];
    expect(guideOf([...sets, null])).toBeNull();
    expect(guideOf([...sets, { reps: '8-10' }])).toBeNull();
    expect(guideOf([])).toBeNull();
  });
});
