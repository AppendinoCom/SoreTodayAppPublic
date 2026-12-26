import { describe, expect, it } from 'vitest';
import type { CardioToday, SuggestedCardio } from '../../../api/types';
import { TEST_CATALOGUE } from '../../../cardio/testCatalogue';
import type { ActivityId } from '../../../cardio/types';
import { startBody } from '../../../live/start/startRequest';
import { cardioAdviceText, lengthText, pacesText, partRows } from './cardioTodayText';
import { distanceGoals, freeStart, goalLine, goalUnit, TIME_GOALS, typedGoal } from './freeCardio';

type Part = SuggestedCardio['parts'][number];

const part = (kind: Part['kind'], block: number, over: Partial<Part> = {}): Part => ({
  ...{ kind, seconds: 60, meters: null, estimated_seconds: 60, effort: 4 },
  ...{ zone_from: 2, zone_to: 2, pace: null, incline: null, round: null },
  block: { at: block, of: 3 },
  ...over,
});
const named = (id: ActivityId) => TEST_CATALOGUE.activities.find((each) => each.id === id)!;
const run = named('run');

describe('the parts of a session', () => {
  it('has a line for the work and one for the rest of an interval set', () => {
    const work = part('work', 2, { seconds: null, meters: 400 });
    const rest = part('recovery', 2, { seconds: 90 });
    const parts = [
      part('warmup', 1, { seconds: 600 }),
      ...[work, rest, work, rest, work],
      part('cooldown', 3, { seconds: 300 }),
    ];
    const rows = partRows({ parts, run_walk: false }, 'km');
    expect(rows.map(({ label, amount }) => `${label} ${amount}`)).toEqual([
      'Warm-up 10:00',
      'Work 3 × 400 m',
      'Rest 2 × 1:30',
      'Cool-down 5:00',
    ]);
    const walked = partRows({ parts: [work, rest], run_walk: true }, 'km');
    expect(walked.map(({ label }) => label)).toEqual(['Run', 'Walk']);
  });

  it('says which day a later session is for', () => {
    const of = (day: string, optional = false) =>
      lengthText({ day, minutes: 30, is_optional: optional } as SuggestedCardio, '2026-12-23');
    expect(of('2026-12-23', true)).toBe('30 min · Optional');
    expect(of('2026-12-25')).toBe('Friday · 30 min');
  });

  it('says where the paces come from', () => {
    const paced = part('steady', 1, { pace: [400, 460] });
    const of = (paces: SuggestedCardio['paces'], activity: ActivityId) =>
      pacesText({ paces, activity, parts: [paced] } as SuggestedCardio);
    expect(of('own', 'run')).toBe('Paces from your recent results');
    expect(of('beginner', 'swim')).toBe('Beginner paces until you log a swim');
    expect(of(null, 'stairs')).toMatch(/^Go by effort/);
    // Sprints have no pace to keep, so there is nothing to say of it.
    const sprints = { paces: 'own', activity: 'run', parts: [part('work', 1)] };
    expect(pacesText(sprints as SuggestedCardio)).toBeNull();
  });
});

describe('why cardio is for the day it is for', () => {
  const advice = (over: Partial<CardioToday['advice']>): string =>
    cardioAdviceText(
      {
        today: '2026-12-23',
        advice: {
          ...{ day: '2026-12-23', reason: 'nothingYet', workout_id: null, planned: null },
          ...{ easy_only: false, for_readiness: false, done_today: [], ...over },
        },
      },
      TEST_CATALOGUE,
    );
  const done = (kind: 'lifting' | 'cardio', name: string | null) => ({
    ...{ workout_id: 'w', kind, name, minutes: 40, meters: 0, covers_day: true },
    modality: kind === 'cardio' ? ('run' as const) : null,
  });

  it('names what was done today', () => {
    const day = '2026-12-25';
    expect(advice({})).toBe('For today: no cardio yet today.');
    const cardio = advice({ day, reason: 'doneToday', done_today: [done('cardio', null)] });
    expect(cardio).toBe(
      `For Friday: today's ${run.name.toLowerCase()} already covers today's cardio.`,
    );
    const lifted = { day, reason: 'trainedToday' } as const;
    expect(advice({ ...lifted, done_today: [done('lifting', 'Upper')] })).toBe(
      'For Friday: you trained Upper today and no cardio is planned for today.',
    );
    expect(advice({ ...lifted, done_today: [done('lifting', null)] })).toBe(
      'For Friday: you trained today and no cardio is planned for today.',
    );
  });
});

describe('cardio started freely', () => {
  const begun = (kind: 'none' | 'time' | 'distance', value: number | null, id: ActivityId) =>
    startBody(freeStart({ kind, value, activity: id }, named(id), 'km'), 'w1');

  it('is named and stored by its goal', () => {
    expect(begun('none', null, 'run')).toEqual({
      ...{ id: 'w1', name: run.name },
      cardio: { activity: 'run', goal: { kind: 'none' } },
    });
    expect(begun('time', 1800, 'run')).toEqual({
      ...{ id: 'w1', name: `${run.name} · 30 min` },
      cardio: { activity: 'run', goal: { kind: 'time', value: 1800 } },
    });
    expect(begun('distance', 5, 'run')).toMatchObject({
      name: `${run.name} · 5 km`,
      cardio: { goal: { kind: 'distance', value: 5000 } },
    });
    expect(begun('time', 750, 'run')).toMatchObject({ name: `${run.name} · 12:30` });
  });

  it('counts a swim and a rower in metres', () => {
    expect(goalUnit('swim', 'mi')).toBe('m');
    const swim = { ...run, id: 'swim' as const, name: 'Swim' };
    expect(freeStart({ kind: 'distance', value: 1500, activity: 'swim' }, swim, 'km')).toEqual({
      ...{ from: 'cardio', name: 'Swim · 1,500 m' },
      cardio: { activity: 'swim', goal: { kind: 'distance', value: 1500 } },
    });
  });

  it('says when a distance is over, on a machine and outside', () => {
    const line = (activity: ActivityId) => goalLine({ kind: 'distance', value: 5, activity });
    expect(line('treadmill')).toMatch(/your machine shows it/);
    expect(line('run')).not.toMatch(/machine/);
  });

  it('offers usual goals and reads a typed one', () => {
    expect(distanceGoals(run, 'mi')).toEqual([1, 3, 5, 13.1]);
    expect(distanceGoals({ ...run, has_distance: false }, 'km')).toEqual([]);
    expect(TIME_GOALS).toContain(1200);
    expect(typedGoal('time', '25')).toBe(1500);
    expect(typedGoal('distance', '7,5')).toBe(7.5);
    expect(typedGoal('distance', '750 m')).toBe(750);
    expect(typedGoal('time', '0')).toBeNull();
  });
});
