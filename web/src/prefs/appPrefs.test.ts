import { describe, expect, it } from 'vitest';
import type { JsonValue } from '../api/types';
import { focusOutcome, parseAppPrefs, visibleTabs, type AppPrefsWeb, KEY } from './appPrefs';

const raw = (values: Record<string, JsonValue>): Record<string, JsonValue> => values;
const prefs = (values: Record<string, JsonValue>): AppPrefsWeb => parseAppPrefs(raw(values));

describe('app focus and tabs', () => {
  it('defaults to Workouts with Wellness off, like the app', () => {
    const p = prefs({});
    expect(p.focus).toBe('workouts');
    expect(p.wellnessEnabled).toBe(false);
    expect(p.wellnessActive).toBe(false);
    expect(visibleTabs(p)).toEqual(['today', 'workouts', 'progress', 'profile']);
    expect(focusOutcome(p)).toBe('workouts');
  });

  it('shows the Wellness tab in Workouts + Wellness', () => {
    const p = prefs({ wellnessEnabled: true });
    expect(visibleTabs(p)).toEqual(['today', 'workouts', 'progress', 'wellness', 'profile']);
    expect(focusOutcome(p)).toBe('workoutsAndWellness');
  });

  it('hides workout surfaces in Wellness focus and keeps Wellness active', () => {
    const p = prefs({ appFocus: 'wellness' });
    expect(p.wellnessEnabled).toBe(false);
    expect(p.wellnessActive).toBe(true);
    expect(visibleTabs(p)).toEqual(['today', 'wellness', 'profile']);
    expect(focusOutcome(p)).toBe('wellness');
  });

  it('reads unknown or malformed values as defaults', () => {
    const p = prefs({
      appFocus: 'nope',
      weightUnit: 'stone',
      sleepGoalMinutes: 5,
      plates: { bar: -1, plates: [0, 25, 25, 10] },
      weekPlanner: { minRestDays: 99 },
    });
    expect(p.focus).toBe('workouts');
    expect(p.weightUnit).toBe('kg');
    expect(p.sleepGoalMinutes).toBe(480);
    expect(p.plates.bar).toBe(20);
    expect(p.plates.plates).toEqual([25, 10]);
    expect(p.weekPlanner.minRestDays).toBe(3);
  });

  it('derives the distance unit from the weight unit and reads wellness toggles', () => {
    const p = prefs({
      weightUnit: 'lb',
      wellnessScores: false,
      readinessApplies: 'auto',
      readinessOnToday: false,
      dailyCheckIn: true,
      sleepGoalMinutes: 465,
    });
    expect(p.distanceUnit).toBe('mi');
    expect(p.scores).toBe(false);
    expect(p.readinessApplies).toBe('auto');
    expect(p.readinessOnToday).toBe(false);
    expect(p.dailyCheckIn).toBe(true);
    expect(p.sleepGoalMinutes).toBe(465);
  });

  it('keeps the app keys and parses value types', () => {
    const p = prefs({
      [KEY.trackEffort]: false,
      [KEY.effortScale]: 'rpe',
      [KEY.timerStyle]: 'mini',
      [KEY.activeGym]: 'gym-1',
      [KEY.bodyWeightGoal]: 80,
      [KEY.birthYear]: 1986.4,
      [KEY.heartRateSource]: 'strap',
    });
    expect(p.trackEffort).toBe(false);
    expect(p.effortScale).toBe('rpe');
    expect(p.timerStyle).toBe('mini');
    expect(p.activeGym).toBe('gym-1');
    expect(p.bodyWeightGoal).toBe(80);
    expect(p.birthYear).toBe(1986);
    expect(p.heartRateSource).toBe('strap');
  });
});
