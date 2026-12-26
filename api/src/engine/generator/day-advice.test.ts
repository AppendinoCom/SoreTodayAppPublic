import { describe, expect, it } from 'vitest';
import { UTC_CALENDAR } from '../calendar/lifter-calendar.js';
import { blockMinutesOf, type PlanItem } from '../week-planner/item.js';
import { strengthAdvice } from './day-advice.js';
import { smartDay, type SmartDayInput } from './smart-day.js';
import { nearestMinutes, readinessOf, smartSettings } from './smart-settings.js';
import type { DoneCardio, TodayTraining } from './today.js';

const TODAY = '2026-12-09';
const nothing: TodayTraining = {
  ...{ liftedIds: [], cardio: [], trainedMuscles: new Set(), open: null },
};
const lifted: TodayTraining = {
  ...{ ...nothing, liftedIds: ['w1'], trainedMuscles: new Set(['Chest']) },
};
const run = (over: Partial<DoneCardio> = {}): DoneCardio => ({
  ...{ workoutId: 'c1', modality: 'run', at: `${TODAY}T06:00:00Z`, seconds: 3000, meters: 9000 },
  ...{ isHard: false, isTiring: true, withLifting: false, coversCardio: true, isSession: true },
  ...{ demand: { systemic: 0.5, legs: 0.6, upper: 0 }, countsAsCardio: true },
  ...over,
});

const lifting = (day: string, focus: string, over: Record<string, unknown> = {}): PlanItem => ({
  ...{ id: `${day}-${focus}`, day, kind: 'strength', sort_order: 0 },
  document: { minutes: 60, reason: 'splitRotation', strength: { source: 'smart', focus }, ...over },
});
const upcoming = [
  lifting('2026-12-14', 'upper'),
  lifting('2026-12-10', 'lower', { workoutId: 'begun-early' }),
  lifting('2026-12-11', 'lower'),
];
const advised = (training: TodayTraining, leftToday = 0, plans: PlanItem[] = upcoming) =>
  strengthAdvice(training, { today: TODAY, leftToday, upcoming: plans });

describe('the day lifting is suggested for', () => {
  it('is today until something covers it', () => {
    expect(advised(nothing)).toMatchObject({ day: TODAY, reason: 'nothingYet', planned: null });
    expect(advised(lifted, 1)).toMatchObject({ day: TODAY, reason: 'plannedToday' });
    // A block of a lifting workout, or a short walk, does not stand for the day.
    for (const done of [run({ withLifting: true }), run({ coversCardio: false })])
      expect(advised({ ...nothing, cardio: [done] })).toMatchObject({ day: TODAY });
    const open = { ...lifted, open: { id: 'w2', isCardio: false } };
    expect(advised(open)).toMatchObject({ reason: 'inProgress', continueId: 'w2' });
  });

  it('is then the plan’s next lifting not begun yet, or tomorrow', () => {
    expect(advised(lifted)).toMatchObject({
      ...{ day: '2026-12-11', reason: 'doneToday', planned: upcoming[2] },
    });
    const ran = { ...nothing, cardio: [run()] };
    expect(advised(ran, 0, [])).toMatchObject({ day: '2026-12-10', reason: 'trainedToday' });
  });
});

describe('what a workout of the day is made from', () => {
  const input = (training: TodayTraining, over: Partial<SmartDayInput> = {}): SmartDayInput => ({
    ...{ workouts: [], cardio: [], workoutIds: new Set(), infoOf: () => undefined },
    ...{ calendar: UTC_CALENDAR, now: new Date(`${TODAY}T18:00:00Z`), today: TODAY },
    ...{ training, advice: advised(training), todays: [], upcoming },
    ...{ againToday: false, planAsUsual: false },
    ...over,
  });

  it('is now for today and the morning of a later day, with what the plan asks there', () => {
    expect(smartDay(input(nothing))).toMatchObject({ day: TODAY, isToday: true, focus: null });
    const later = smartDay(input(lifted));
    expect(later).toMatchObject({ day: '2026-12-11', isToday: false, focus: 'lower' });
    expect(later.moment.toISOString()).toBe('2026-12-11T08:00:00.000Z');
    expect(later.plans.map(({ day }) => day)).toEqual(['2026-12-14']);
  });

  it('spares what was lifted earlier for a second session today', () => {
    const again = smartDay(input(lifted, { againToday: true }));
    expect(again).toMatchObject({ day: TODAY, againToday: true, focus: null });
    expect(again.recovery.find(({ muscle }) => muscle === 'Chest')?.freshness ?? 1).toBeLessThan(1);
    // Asked for on a day with nothing done it means nothing.
    expect(smartDay(input(nothing, { againToday: true })).againToday).toBe(false);
  });

  it('counts the plans ahead unless asked not to', () => {
    const hard = { type: 'run', effort: 'hard', importance: 'key', distanceKm: 20 };
    const race: PlanItem = {
      ...{ id: 'race', day: '2026-12-10', kind: 'cardio', sort_order: 0 },
      document: { minutes: 110, fixed: true, reason: 'yourPlan', activity: hard },
    };
    const ahead = input(nothing, { upcoming: [race] });
    expect(smartDay(ahead).ahead).toMatchObject({ spared: 'legs', because: race });
    expect(smartDay({ ...ahead, planAsUsual: true }).ahead).toMatchObject({ because: null });
  });
});

describe('what the settings say', () => {
  const settings = (values: Record<string, unknown>) => new Map(Object.entries(values));

  it('is the app’s defaults until the lifter says otherwise', () => {
    expect(smartSettings(new Map())).toMatchObject({
      profile: { goal: 'buildMuscle', split: 'fullBody', level: 'intermediate', withRir: false },
      ...{ hasProfile: false, sessionMinutes: 60, taste: { variety: 'medium' } },
    });
    const own = smartSettings(
      settings({
        trainingProfile: { level: 'advanced', prescribeRir: true, variety: 'low' },
        ...{ 'exercisePreference.lib.1': 'never', 'exercisePreference.lib.2': 'sometimes' },
      }),
    );
    expect(own.profile).toMatchObject({ level: 'advanced', withRir: true });
    expect([...own.taste.preferences]).toEqual([['lib.1', 'never']]);
    // Effort hidden everywhere is hidden here too.
    const quiet = { trainingProfile: { prescribeRir: true }, trackEffort: false };
    expect(smartSettings(settings(quiet)).profile.withRir).toBe(false);
  });

  it('takes the closest length on offer, the shorter of two', () => {
    expect([10, 25, 50, 60, 240].map(nearestMinutes)).toEqual([20, 20, 45, 60, 90]);
  });

  it('reads a Readiness answer only while it may change the training', () => {
    const answer = { level: 'lighter', choice: 'hold', band: 'moderate', score: 47.6 };
    const read = (over: Record<string, unknown>, rest: Record<string, unknown> = {}) =>
      readinessOf(
        settings({
          ...{ wellnessEnabled: true, [`readinessPlan.${TODAY}`]: { ...answer, ...over } },
          ...rest,
        }),
        TODAY,
        new Set(['here']),
      );
    expect(read({})).toEqual({ level: 'hold', band: 'moderate', score: 48 });
    const none = { level: 'none', band: null, score: null };
    for (const over of [{ applied: true }, { cardioOnly: true }, { choice: 'rest' }, { level: 1 }])
      expect(read(over), JSON.stringify(over)).toEqual(none);
    // The workout that took it is there, or was thrown away.
    expect(read({ applied: true, appliedTo: 'here' })).toEqual(none);
    expect(read({ applied: true, appliedTo: 'gone' })).toMatchObject({ level: 'hold' });
    expect(read({}, { wellnessEnabled: false })).toEqual(none);
    expect(read({}, { readinessAdjusts: false })).toEqual(none);
    expect(read({}, { wellnessEnabled: false, appFocus: 'wellness' })).toMatchObject({
      level: 'hold',
    });
  });
});

it('counts the cardio after lifting only on a day of lifting', () => {
  const block = (minutes: number, isSkipped = false): PlanItem => ({
    ...{ id: `b${minutes}`, day: TODAY, kind: 'cardio', sort_order: 1 },
    document: {
      ...{ minutes, reason: 'afterLifting', ...(isSkipped && { skipped: true }) },
      cardio: { type: 'easy', modality: 'bike', afterLifting: true },
    },
  });
  expect(blockMinutesOf([block(15)])).toBeNull();
  expect(blockMinutesOf([lifting(TODAY, 'upper')])).toBeNull();
  expect(blockMinutesOf([lifting(TODAY, 'upper'), block(15), block(10)])).toBe(25);
});
