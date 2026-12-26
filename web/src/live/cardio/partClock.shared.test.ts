import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import {
  elapsed,
  newClock,
  phaseOf,
  pressed,
  settled,
  type PartClock,
  type Press,
} from './partClock';

/** The app's clock over the same cases: `app/test/domain/cardio/cardio_guide_shared_test.dart`. */
interface Session {
  name: string;
  sets: { seconds?: number; meters?: number }[];
  estimated: number[];
  clocks: { name: string; steps: { at: number; do: Press | 'look'; expect: object }[] }[];
}

const { sessions } = JSON.parse(
  readFileSync(new URL('../../../../fixtures/cardio-guide.json', import.meta.url), 'utf8'),
) as { sessions: Session[] };

const START = Date.parse('2026-12-22T18:00:00.000Z');

describe.each(sessions.filter(({ clocks }) => clocks.length > 0))(
  '$name',
  ({ sets, estimated, clocks }) => {
    const parts = sets.map(({ seconds }, at) => ({
      seconds: seconds ?? null,
      estimated_seconds: estimated[at]!,
    }));
    const look = (clock: PartClock, now: number) => {
      const phase = phaseOf(clock, parts, now);
      return {
        ...{ index: clock.index, done: clock.done, elapsed: elapsed(clock, now) },
        ...{ left: phase?.left ?? null, countdown: phase?.countdown ?? null },
        to_go: phase?.toGo ?? null,
      };
    };

    it.each(clocks)('$name', ({ steps }) => {
      let clock = newClock(parts);
      for (const { at, do: press, expect: expected } of steps) {
        const now = START + at * 1000;
        clock = press === 'look' ? settled(clock, parts, now) : pressed(clock, parts, press, now);
        expect(look(clock, now), `${press} at ${at}`).toEqual(expected);
      }
    });
  },
);
