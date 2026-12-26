import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import {
  activityLog,
  activityYear,
  activityYears,
  currentWeekRun,
} from '../../engine/stats/activity-year.js';
import {
  goalDirection,
  weeksToGoal,
  weightRate,
  type WeighIn,
} from '../../engine/stats/body-weight.js';
import { muscleProgress } from '../../engine/stats/muscle-progress.js';
import { progressVerdict } from '../../engine/stats/progress-verdict.js';
import { partRecovery } from '../../engine/stats/part-recovery.js';
import { muscleRecovery } from '../../engine/stats/recovery.js';
import {
  exerciseTrend,
  keyLifts,
  progressWindow,
  windowSets,
} from '../../engine/stats/strength-trend.js';
import { infosOf, logOf, type CaseExercises, type CaseWorkout } from '../../testing/shared-log.js';

/** The cases the app's tests read too: the app is the reference. */

const fixture = <T>(name: string): T =>
  JSON.parse(
    readFileSync(new URL(`../../../../fixtures/${name}.json`, import.meta.url), 'utf8'),
  ) as T;

interface StrengthFixture {
  now: string;
  exercises: CaseExercises;
  cases: {
    name: string;
    weeks: string[];
    weightPerWeek: number | null;
    workouts: CaseWorkout[];
    expected: { keyLifts: unknown; muscles: unknown; verdicts: Record<string, unknown> };
  }[];
}

describe('progress of lifts and muscles, the same cases as the app', () => {
  const { now: at, exercises, cases } = fixture<StrengthFixture>('strength-progress');
  const now = new Date(at);
  const infoOf = infosOf(exercises);

  it.each(cases)('$name', ({ weeks, weightPerWeek, workouts, expected }) => {
    const log = logOf(workouts);
    const programs = new Map([['p', { weeks: weeks.map((kind) => ({ kind })) }]]);
    const window = progressWindow(now);
    const lifts = keyLifts(
      [...windowSets(log, window, programs)].flatMap(([id, sets]) => exerciseTrend(id, sets) ?? []),
    );
    const muscles = muscleProgress(log, infoOf, window, programs);
    expect(
      lifts.map(({ exerciseId, change, direction, sessions, countsRir }) => ({
        exerciseId,
        change,
        direction,
        sessions,
        countsRir,
      })),
    ).toEqual(expected.keyLifts);
    expect(
      muscles.map(({ noTrendReason, lifts: own, ...muscle }) => ({
        ...muscle,
        reason: noTrendReason,
        lifts: own.map((lift) => lift.exerciseId),
      })),
    ).toEqual(expected.muscles);
    for (const [goal, verdict] of Object.entries(expected.verdicts))
      expect(
        progressVerdict({
          goal,
          workouts: log,
          now,
          muscles,
          lifts,
          weightPerWeek,
          dayOf: (moment) => moment.slice(0, 10),
        }),
        goal,
      ).toEqual(verdict);
  });
});

interface RecoveryFixture {
  now: string;
  exercises: CaseExercises;
  cases: {
    name: string;
    workouts: CaseWorkout[];
    expected: Record<string, unknown>;
    parts: { part: string; freshness: number; readyAt: string | null }[];
  }[];
}

describe('recovery of the muscles, the same cases as the app', () => {
  const { now, exercises, cases } = fixture<RecoveryFixture>('muscle-recovery');

  it.each(cases)('$name', ({ workouts, expected, parts }) => {
    const recovery = muscleRecovery(logOf(workouts), infosOf(exercises), new Date(now));
    const tired = recovery.filter((muscle) => muscle.freshness < 1);
    expect(
      Object.fromEntries(
        tired.map(({ muscle, freshness, isReady, readyAt }) => [
          muscle,
          { freshness, isReady, readyAt },
        ]),
      ),
    ).toEqual(expected);
    expect(partRecovery(recovery)).toEqual(
      parts.map(({ freshness, ...part }) => ({ ...part, freshness: expect.closeTo(freshness, 9) })),
    );
  });
});

interface ActivityFixture {
  cases: {
    name: string;
    year: number;
    today: string;
    firstWeekday: number;
    workouts: CaseWorkout[];
    expected: unknown;
  }[];
}

describe('the activity of a year, the same cases as the app', () => {
  it.each(fixture<ActivityFixture>('activity-year').cases)(
    '$name',
    ({ year, today, firstWeekday, workouts, expected }) => {
      const calendar = { utcOffsetMinutes: 0, firstWeekday };
      const log = activityLog(logOf(workouts), calendar);
      const { weekStarts, ...figures } = activityYear(log, year, today, calendar);
      expect({
        ...figures,
        weeks: weekStarts.length,
        firstWeek: weekStarts[0],
        lastWeek: weekStarts.at(-1),
        years: activityYears(log, today),
        currentRun: currentWeekRun(log, today, calendar),
        levels: Object.fromEntries(log.days.map(({ day, level }) => [day, level])),
      }).toEqual(expected);
    },
  );
});

interface WeightFixture {
  cases: {
    name: string;
    today: string;
    goal: number;
    weighIns: WeighIn[];
    expected: { rate: unknown; weeksToGoal: number | null; direction: string };
  }[];
}

describe('the rate of the body weight, the same cases as the app', () => {
  it.each(fixture<WeightFixture>('body-weight-rate').cases)(
    '$name',
    ({ today, goal, weighIns, expected }) => {
      const rate = weightRate(weighIns, today);
      const [before = 0, latest = 0] = weighIns.slice(-2).map((weighIn) => weighIn.kilograms);
      expect(rate).toEqual(expected.rate);
      expect(rate === null ? null : weeksToGoal(latest, goal, rate.kilogramsPerWeek)).toEqual(
        expected.weeksToGoal,
      );
      expect(goalDirection(before, latest, goal)).toBe(expected.direction);
    },
  );
});
