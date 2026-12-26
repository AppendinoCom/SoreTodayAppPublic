import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { UTC_CALENDAR } from '../../engine/calendar/lifter-calendar.js';
import {
  cardioActivities,
  type CardioActivity,
  type CardioLogEntry,
  type ExerciseKind,
} from '../../engine/cardio/log.js';
import { prefsOf, type TrainingGoal } from '../../engine/cardio/prefs.js';
import { cardioProgress, type ModalityStats } from '../../engine/cardio/stats.js';
import { weekCardioTarget, weeklyMix, weekProgress } from '../../engine/cardio/week.js';

type Row = Record<string, unknown>;
interface SharedCases {
  today: string;
  week_starts: string[];
  exercises: Record<string, ExerciseKind>;
  logs: Record<string, CardioLogEntry[]>;
  progress: {
    log: string;
    activities: Row[];
    weeks: Row[];
    on_target: number | null;
    modalities: Row[];
  }[];
  weeks: {
    goal: TrainingGoal;
    json: unknown;
    log: string;
    mix: Row;
    done: Row;
    target: number | null;
    target_deload: number | null;
  }[];
}

// The app is the reference: app/test/domain/cardio/cardio_progress_shared_test.dart reads the same file.
const cases = JSON.parse(
  readFileSync(new URL('../../../../fixtures/cardio-progress.json', import.meta.url), 'utf8'),
) as SharedCases;

const logOf = (name: string): CardioActivity[] =>
  cardioActivities(cases.logs[name] ?? [], (id) => cases.exercises[id]);
const rounded = (value: number, digits: number): number => Number(value.toFixed(digits));

const activityRow = (a: CardioActivity): Row => ({
  workout: a.workoutId,
  modality: a.modality,
  seconds: a.seconds,
  meters: a.meters,
  hard: a.isHard,
  heart_rate: a.heartRate,
  zone_seconds: a.zoneSeconds,
  target_zone: a.targetZone,
});

const modalityRow = (m: ModalityStats): Row => ({
  modality: m.modality,
  seconds: m.seconds,
  meters: m.meters,
  sessions: m.sessions,
  pace: m.pace.map((p) => ({ workout: p.workoutId, pace: rounded(p.pace, 3) })),
  best: m.best.map(({ meters, seconds }) => ({ meters, seconds })),
  longest: m.longest?.workoutId ?? null,
  farthest: m.farthest?.workoutId ?? null,
});

describe('cardio over time (shared cases with the app)', () => {
  it.each(cases.progress)('reads the log "$log"', (c) => {
    const activities = logOf(c.log);
    const progress = cardioProgress(activities, UTC_CALENDAR, cases.week_starts);
    expect(activities.map(activityRow)).toEqual(c.activities);
    expect(
      progress.weeks.map((week) => ({
        start: week.weekStart,
        seconds: week.seconds,
        meters: week.meters,
        zone_seconds: week.zoneSeconds,
      })),
    ).toEqual(c.weeks);
    expect(progress.onTarget === null ? null : rounded(progress.onTarget, 6)).toBe(c.on_target);
    expect(progress.modalities.map(modalityRow)).toEqual(c.modalities);
  });

  it.each(cases.weeks)('plans the week of $goal $json after "$log"', (c) => {
    const prefs = prefsOf(c.json, c.goal);
    const history = logOf(c.log);
    const { today } = cases;
    const mix = weeklyMix({ prefs, goal: c.goal, history, today, calendar: UTC_CALENDAR });
    const done = weekProgress(history, today, UTC_CALENDAR);
    expect({
      easy: mix.easy,
      hard: mix.hard,
      minutes: mix.minutes,
      after_lifting: mix.afterLiftingMinutes,
      session: mix.sessionMinutes,
      weeks_before: mix.weeksBefore,
      easy_start: mix.isEasyStart,
    }).toEqual(c.mix);
    expect({
      easy: done.easyDone,
      hard: done.hardDone,
      minutes: done.minutesDone,
      meters: done.metersDone,
    }).toEqual(c.done);
    expect(weekCardioTarget(prefs, 'normal')).toBe(c.target);
    expect(weekCardioTarget(prefs, 'deload')).toBe(c.target_deload);
  });
});
