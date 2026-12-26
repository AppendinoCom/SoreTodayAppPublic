import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/tonight.json' with { type: 'json' };
import type { ExerciseKind } from '../cardio/log.js';
import { loadPoints, type LoadEntry, type LoadSet } from './load-points.js';
import { tonightOf, type NightFacts } from './tonight.js';

const kinds = new Map(Object.entries(shared.exercises as Record<string, ExerciseKind>));
const nothing = {
  ...{ reps: null, weight: null, weightText: null },
  ...{ seconds: null, meters: null, rir: null, cardio: null },
};

describe('load points of a day', () => {
  it.each(shared.loads.map((entry) => [entry.name, entry] as const))('%s', (_, entry) => {
    const done = entry.done.map((exercise) => ({
      ...exercise,
      sets: exercise.sets.map((set) => ({ ...nothing, ...set }) as LoadSet),
    })) as LoadEntry[];
    expect(loadPoints(done, (id) => kinds.get(id))).toBeCloseTo(entry.points, 9);
  });
});

/** The wall clock of the cases as moments of a phone two hours east of UTC. */
const OFFSET = 120;
const moment = (clock: string) => new Date(Date.parse(`${clock}Z`) - OFFSET * 60_000).toISOString();

function withMoments(day: NightFacts): NightFacts {
  const sleep = day.document?.['sleep'] as Record<string, unknown> | undefined;
  if (sleep === undefined) return day;
  const told = Object.entries(sleep).map(([key, value]) => [
    key,
    typeof value === 'string' ? moment(value) : value,
  ]);
  return { ...day, document: { ...day.document, sleep: Object.fromEntries(told) } };
}

const clock = (minute: number | null) =>
  minute === null
    ? null
    : [Math.floor(minute / 60), minute % 60].map((n) => String(n).padStart(2, '0')).join(':');

describe('tonight', () => {
  it.each(shared.nights.map((entry) => [entry.name, entry] as const))('%s', (_, entry) => {
    const days = Object.entries(entry.days as Record<string, NightFacts>);
    const tonight = tonightOf({
      today: shared.today,
      days: new Map(days.map(([day, facts]) => [day, withMoments(facts)])),
      goalMinutes: entry.goal,
      loadPoints: entry.loadPoints,
      utcOffsetMinutes: OFFSET,
    });
    expect({
      needed: tonight.neededMinutes,
      debt: tonight.debtMinutes,
      bedtime: clock(tonight.bedtimeMinute),
    }).toEqual({ needed: entry.needed, debt: entry.debt, bedtime: entry.bedtime });
  });
});
