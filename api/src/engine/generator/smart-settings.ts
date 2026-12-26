import type { TrainingGoal } from '../cardio/prefs.js';
import { isRecord } from '../plan/program-day.js';
import { tipSettingsOf, type TipSettings } from '../tips/tip-settings.js';
import { plannerProfile } from '../week-planner/candidates.js';
import { dayAnswerOf, isUsedUp } from '../wellness/readiness-offer.js';
import { readinessPlanKey } from '../wellness/readiness-plan.js';
import {
  PREFERENCES,
  PREFERENCE_PREFIX,
  VARIETIES,
  type Preference,
  type Taste,
} from './appeal.js';
import { LEVELS } from './prescription.js';
import { AS_PLANNED, type ReadinessAdjustment } from './readiness.js';
import type { SmartProfile } from './smart.js';

/** What the lifter's settings say about their Smart workouts, by the keys the app stores. */

const PROFILE_KEY = 'trainingProfile';

/** The lengths a workout can be made for, in minutes. */
export const SMART_MINUTES = [20, 30, 45, 60, 75, 90] as const;

/** The offered length closest to `minutes`, the shorter of two as close. */
export const nearestMinutes = (minutes: number): number =>
  SMART_MINUTES.reduce<number>(
    (best, each) => (Math.abs(best - minutes) <= Math.abs(each - minutes) ? best : each),
    SMART_MINUTES[0],
  );

export interface SmartSettings {
  profile: SmartProfile;
  /** Whether the lifter ever set up their training profile. */
  hasProfile: boolean;
  sessionMinutes: number;
  taste: Taste;
  tips: TipSettings;
}

function tasteOf(settings: ReadonlyMap<string, unknown>, variety: unknown): Taste {
  const marks = [...settings].flatMap(([key, value]) => {
    const mark = PREFERENCES.find((each) => each === value);
    return key.startsWith(PREFERENCE_PREFIX) && mark !== undefined
      ? [[key.slice(PREFERENCE_PREFIX.length), mark] satisfies [string, Preference]]
      : [];
  });
  return {
    preferences: new Map(marks),
    variety: VARIETIES.find((each) => each === variety) ?? 'medium',
  };
}

export function smartSettings(settings: ReadonlyMap<string, unknown>): SmartSettings {
  const stored = settings.get(PROFILE_KEY);
  const json = isRecord(stored) ? stored : {};
  const { goal, split, sessionMinutes } = plannerProfile(stored);
  const tips = tipSettingsOf(settings);
  return {
    profile: {
      goal: goal satisfies TrainingGoal,
      split,
      level: LEVELS.find((level) => level === json['level']) ?? 'intermediate',
      // No effort targets where effort is not tracked, whatever the profile asks for.
      withRir: json['prescribeRir'] === true && tips.tracksEffort,
    },
    hasProfile: stored !== undefined && stored !== null,
    sessionMinutes,
    taste: tasteOf(settings, json['variety']),
    tips,
  };
}

const isOn = (value: unknown, other: boolean): boolean =>
  typeof value === 'boolean' ? value : other;

/** Whether what the lifter answered about their Readiness changes their training. */
export const adjustsTraining = (settings: ReadonlyMap<string, unknown>): boolean =>
  (settings.get('appFocus') === 'wellness' || isOn(settings.get('wellnessEnabled'), false)) &&
  isOn(settings.get('wellnessScores'), true) &&
  isOn(settings.get('readinessAdjusts'), true);

/** The day was answered *Go lighter*: its cardio is easy only (the app's `dayEaseOf`). */
export function isLighterDay(settings: ReadonlyMap<string, unknown>, day: string): boolean {
  const answer = settings.get(readinessPlanKey(day));
  return adjustsTraining(settings) && isRecord(answer) && answer['choice'] === 'lighter';
}

/**
 * What the day's Readiness answer asks of a Smart workout (the app's `smartReadinessProvider`):
 * nothing without one, for an answer about the cardio alone and once a workout of `workoutIds`
 * took it.
 */
export function readinessOf(
  settings: ReadonlyMap<string, unknown>,
  day: string,
  workoutIds: ReadonlySet<string>,
): ReadinessAdjustment {
  const answer = dayAnswerOf(settings.get(readinessPlanKey(day)));
  if (!adjustsTraining(settings) || answer === null) return AS_PLANNED;
  const { choice, band, score } = answer;
  if (answer.cardioOnly || isUsedUp(answer, workoutIds)) return AS_PLANNED;
  return choice === 'hold' || choice === 'lighter' ? { level: choice, band, score } : AS_PLANNED;
}
