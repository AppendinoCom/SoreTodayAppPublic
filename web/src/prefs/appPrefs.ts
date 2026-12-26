import type { JsonValue } from '../api/types';
import { locale, t } from '../text/text';

export type AppFocus = 'workouts' | 'wellness';
export type WeightUnit = 'kg' | 'lb';
export type DistanceUnit = 'km' | 'mi';
export type SuggestedWeightStep = 'usual' | 'fine' | 'whole' | 'coarse';
export type EffortScale = 'rir' | 'rpe';
export type TimerStyle = 'normal' | 'mini' | 'automatic';
export type TimerBeep = 'off' | 'end' | 'last5' | 'last10';
export type ReadinessApplies = 'ask' | 'auto';
export type HeartRateSource = 'automatic' | 'watch' | 'strap' | 'none';
export type HeartRatePrimary = 'strap' | 'watch';
export type AppTab = 'today' | 'workouts' | 'progress' | 'wellness' | 'profile';

export interface PlatesConfig {
  bar: number;
  dumbbell: number;
  otherBar: number;
  plates: number[];
}

export interface WeekPlannerConfig {
  minRestDays: number;
}

/** Storage keys of the app's synced preferences (app/lib/domain/settings). */
export const KEY = {
  focus: 'appFocus',
  wellnessEnabled: 'wellnessEnabled',
  dailyCheckIn: 'dailyCheckIn',
  checkInShown: 'checkInShown',
  sorenessOnToday: 'sorenessOnToday',
  trainingLoadShown: 'trainingLoadShown',
  muscleRecoveryShown: 'muscleRecoveryShown',
  biomarkersShown: 'biomarkersShown',
  biologicalAgeShown: 'biologicalAgeShown',
  sleepShown: 'sleepShown',
  energyShown: 'energyShown',
  tonightShown: 'tonightShown',
  activityShown: 'activityShown',
  scores: 'wellnessScores',
  readinessOnToday: 'readinessOnToday',
  readinessAdjusts: 'readinessAdjusts',
  sleepGoalMinutes: 'sleepGoalMinutes',
  readinessApplies: 'readinessApplies',
  weightUnit: 'weightUnit',
  weightStep: 'suggestedWeightStep',
  distanceUnit: 'distanceUnit',
  effortScale: 'effortScale',
  trackEffort: 'trackEffort',
  timerEnabled: 'timerEnabled',
  timerStyle: 'timerStyle',
  timerBeep: 'timerBeep',
  allowExtraSets: 'allowExtraSets',
  showProgressTips: 'showProgressTips',
  showPlatesCalculator: 'showPlatesCalculator',
  showSchedule: 'showSchedule',
  plates: 'plates',
  activeGym: 'activeGym',
  bodyWeightGoal: 'bodyWeightGoal',
  birthYear: 'birthYear',
  maxHeartRate: 'maxHeartRate',
  heartZones: 'heartZones',
  zoneAlerts: 'zoneAlerts',
  heartRateSource: 'heartRateSource',
  heartRatePrimary: 'heartRatePrimary',
  phaseHaptics: 'phaseHaptics',
  phaseCues: 'phaseCues',
  strapName: 'strapName',
  weekPlanner: 'weekPlanner',
  trainingProfile: 'trainingProfile',
} as const;

export const DEFAULT_PLATES: PlatesConfig = {
  bar: 20,
  dumbbell: 2.5,
  otherBar: 15,
  plates: [25, 20, 15, 10, 5, 2.5, 1.25],
};

export interface AppPrefsWeb {
  focus: AppFocus;
  wellnessEnabled: boolean;
  wellnessActive: boolean;
  dailyCheckIn: boolean;
  checkInShown: boolean;
  sorenessOnToday: boolean;
  trainingLoadShown: boolean;
  muscleRecoveryShown: boolean;
  biomarkersShown: boolean;
  biologicalAgeShown: boolean;
  sleepShown: boolean;
  energyShown: boolean;
  tonightShown: boolean;
  activityShown: boolean;
  scores: boolean;
  readinessOnToday: boolean;
  readinessAdjusts: boolean;
  sleepGoalMinutes: number;
  readinessApplies: ReadinessApplies;
  weightUnit: WeightUnit;
  weightStep: SuggestedWeightStep;
  distanceUnit: DistanceUnit;
  effortScale: EffortScale;
  trackEffort: boolean;
  timerEnabled: boolean;
  timerStyle: TimerStyle;
  timerBeep: TimerBeep;
  allowExtraSets: boolean;
  showProgressTips: boolean;
  showPlatesCalculator: boolean;
  showSchedule: boolean;
  plates: PlatesConfig;
  activeGym: string | null;
  bodyWeightGoal: number | null;
  birthYear: number | null;
  maxHeartRate: number | null;
  heartZones: string | null;
  zoneAlerts: boolean;
  heartRateSource: HeartRateSource;
  heartRatePrimary: HeartRatePrimary;
  phaseHaptics: boolean;
  phaseCues: boolean;
  strapName: string | null;
  weekPlanner: WeekPlannerConfig;
}

export type FocusOutcome = 'workouts' | 'workoutsAndWellness' | 'wellness';

function boolOf(raw: Record<string, JsonValue>, key: string, fallback: boolean): boolean {
  const value = raw[key];
  return typeof value === 'boolean' ? value : fallback;
}

function numberIn(
  raw: Record<string, JsonValue>,
  key: string,
  min: number,
  max: number,
  fallback: number,
): number {
  const value = raw[key];
  return typeof value === 'number' && Number.isFinite(value) && value >= min && value <= max
    ? value
    : fallback;
}

function choiceOf<T extends string>(
  raw: Record<string, JsonValue>,
  key: string,
  values: readonly T[],
  fallback: T,
): T {
  const value = raw[key];
  return typeof value === 'string' && (values as readonly string[]).includes(value)
    ? (value as T)
    : fallback;
}

function platesOf(raw: Record<string, JsonValue>): PlatesConfig {
  const value = raw[KEY.plates];
  if (!value || typeof value !== 'object' || Array.isArray(value)) return DEFAULT_PLATES;
  const map = value as Record<string, JsonValue>;
  const weight = (key: string, fallback: number) => {
    const item = map[key];
    return typeof item === 'number' && Number.isFinite(item) && item >= 0 ? item : fallback;
  };
  const plates = Array.isArray(map['plates'])
    ? map['plates'].filter((p): p is number => typeof p === 'number' && p > 0 && Number.isFinite(p))
    : [];
  const tidy = [...new Set(plates.map((p) => Math.round(p * 1000) / 1000))].sort((a, b) => b - a);
  return {
    bar: weight('bar', DEFAULT_PLATES.bar),
    dumbbell: weight('dumbbell', DEFAULT_PLATES.dumbbell),
    otherBar: weight('otherBar', DEFAULT_PLATES.otherBar),
    plates: tidy.length > 0 ? tidy : DEFAULT_PLATES.plates,
  };
}

function weekPlannerOf(raw: Record<string, JsonValue>): WeekPlannerConfig {
  const value = raw[KEY.weekPlanner];
  const map =
    value && typeof value === 'object' && !Array.isArray(value)
      ? (value as Record<string, JsonValue>)
      : {};
  const minRest = typeof map['minRestDays'] === 'number' ? Math.round(map['minRestDays']) : 1;
  return { minRestDays: Math.min(3, Math.max(0, minRest)) };
}

function parseWellnessPrefs(raw: Record<string, JsonValue>) {
  const focus = choiceOf(raw, KEY.focus, ['workouts', 'wellness'] as const, 'workouts');
  const wellnessEnabled = boolOf(raw, KEY.wellnessEnabled, false);
  return {
    focus,
    wellnessEnabled,
    wellnessActive: focus === 'wellness' || wellnessEnabled,
    dailyCheckIn: boolOf(raw, KEY.dailyCheckIn, false),
    checkInShown: boolOf(raw, KEY.checkInShown, true),
    sorenessOnToday: boolOf(raw, KEY.sorenessOnToday, true),
    trainingLoadShown: boolOf(raw, KEY.trainingLoadShown, true),
    muscleRecoveryShown: boolOf(raw, KEY.muscleRecoveryShown, true),
    biomarkersShown: boolOf(raw, KEY.biomarkersShown, true),
    biologicalAgeShown: boolOf(raw, KEY.biologicalAgeShown, true),
    sleepShown: boolOf(raw, KEY.sleepShown, true),
    energyShown: boolOf(raw, KEY.energyShown, true),
    tonightShown: boolOf(raw, KEY.tonightShown, true),
    activityShown: boolOf(raw, KEY.activityShown, true),
    scores: boolOf(raw, KEY.scores, true),
    readinessOnToday: boolOf(raw, KEY.readinessOnToday, true),
    readinessAdjusts: boolOf(raw, KEY.readinessAdjusts, true),
    sleepGoalMinutes: numberIn(raw, KEY.sleepGoalMinutes, 360, 600, 480),
    readinessApplies: choiceOf(raw, KEY.readinessApplies, ['ask', 'auto'] as const, 'ask'),
  };
}

const parseTimerPrefs = (raw: Record<string, JsonValue>) => ({
  timerEnabled: boolOf(raw, KEY.timerEnabled, true),
  timerStyle: choiceOf(raw, KEY.timerStyle, ['normal', 'mini', 'automatic'] as const, 'automatic'),
  timerBeep: choiceOf(raw, KEY.timerBeep, ['off', 'end', 'last5', 'last10'] as const, 'last10'),
});

function parseWorkoutPrefs(raw: Record<string, JsonValue>) {
  const weightUnit = choiceOf(raw, KEY.weightUnit, ['kg', 'lb'] as const, 'kg');
  const choice = raw[KEY.distanceUnit];
  const distanceUnit: DistanceUnit =
    choice === 'km' || choice === 'mi' ? choice : weightUnit === 'lb' ? 'mi' : 'km';
  return {
    weightUnit,
    weightStep: choiceOf(
      raw,
      KEY.weightStep,
      ['usual', 'fine', 'whole', 'coarse'] as const,
      'usual',
    ),
    distanceUnit,
    effortScale: choiceOf(raw, KEY.effortScale, ['rir', 'rpe'] as const, 'rir'),
    trackEffort: boolOf(raw, KEY.trackEffort, true),
    ...parseTimerPrefs(raw),
    allowExtraSets: boolOf(raw, KEY.allowExtraSets, false),
    showProgressTips: boolOf(raw, KEY.showProgressTips, true),
    showPlatesCalculator: boolOf(raw, KEY.showPlatesCalculator, true),
    showSchedule: boolOf(raw, KEY.showSchedule, true),
    plates: platesOf(raw),
    activeGym: typeof raw[KEY.activeGym] === 'string' ? (raw[KEY.activeGym] as string) : null,
    bodyWeightGoal:
      typeof raw[KEY.bodyWeightGoal] === 'number' && (raw[KEY.bodyWeightGoal] as number) > 0
        ? (raw[KEY.bodyWeightGoal] as number)
        : null,
    birthYear:
      typeof raw[KEY.birthYear] === 'number' ? Math.round(raw[KEY.birthYear] as number) : null,
    maxHeartRate:
      typeof raw[KEY.maxHeartRate] === 'number'
        ? Math.round(raw[KEY.maxHeartRate] as number)
        : null,
    heartZones: typeof raw[KEY.heartZones] === 'string' ? (raw[KEY.heartZones] as string) : null,
    zoneAlerts: boolOf(raw, KEY.zoneAlerts, true),
    heartRateSource: choiceOf(
      raw,
      KEY.heartRateSource,
      ['automatic', 'watch', 'strap', 'none'] as const,
      'automatic',
    ),
    heartRatePrimary: choiceOf(raw, KEY.heartRatePrimary, ['strap', 'watch'] as const, 'strap'),
    phaseHaptics: boolOf(raw, KEY.phaseHaptics, true),
    phaseCues: boolOf(raw, KEY.phaseCues, true),
    strapName: typeof raw[KEY.strapName] === 'string' ? (raw[KEY.strapName] as string) : null,
    weekPlanner: weekPlannerOf(raw),
  };
}

/** Parses the synced settings map with the app's defaults and fallbacks. */
export function parseAppPrefs(raw: Record<string, JsonValue>): AppPrefsWeb {
  return { ...parseWellnessPrefs(raw), ...parseWorkoutPrefs(raw) };
}

export function focusOutcome(prefs: Pick<AppPrefsWeb, 'focus' | 'wellnessEnabled'>): FocusOutcome {
  if (prefs.focus === 'wellness') return 'wellness';
  return prefs.wellnessEnabled ? 'workoutsAndWellness' : 'workouts';
}

export function focusOutcomeLabel(outcome: FocusOutcome): string {
  return outcome === 'workouts'
    ? t('Workouts')
    : outcome === 'workoutsAndWellness'
      ? t('Workouts + Wellness')
      : t('Wellness');
}

/** The tabs the app shows (docs/APP_FOCUS.md 1.1), in order. */
export function visibleTabs(prefs: Pick<AppPrefsWeb, 'focus' | 'wellnessEnabled'>): AppTab[] {
  if (prefs.focus === 'wellness') return ['today', 'wellness', 'profile'];
  return [
    'today',
    'workouts',
    'progress',
    ...(prefs.wellnessEnabled ? (['wellness'] as const) : []),
    'profile',
  ];
}

export function weightUnitLabel(unit: WeightUnit): string {
  return unit === 'kg' ? 'kg' : 'lb';
}

const POUNDS_IN_KG = 2.20462;

/** A stored weight in the lifter's unit. Weights are always stored in kilograms. */
export const displayedWeight = (kilograms: number, unit: WeightUnit): number =>
  unit === 'kg' ? kilograms : Math.round(kilograms * POUNDS_IN_KG * 10) / 10;

export function formatWeightOf(kilograms: number, unit: WeightUnit, digits = 1): string {
  const shown = displayedWeight(kilograms, unit);
  return `${new Intl.NumberFormat(locale(), { maximumFractionDigits: digits }).format(shown)} ${unit}`;
}

/** What the lifter typed, as it is stored; not rounded, as the app keeps it. */
export function fromDisplayedWeight(value: number, unit: WeightUnit): number {
  return unit === 'kg' ? value : value / POUNDS_IN_KG;
}
