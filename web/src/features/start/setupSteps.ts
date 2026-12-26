import type { FocusOutcome } from '../../prefs/appPrefs';

/** Every step of the app's first start, in its order (`OnboardingStep`), by the name it is kept under. */
const APP_STEPS = [
  'welcome',
  'focus',
  'goal',
  'experience',
  'days',
  'place',
  'connect',
  'checkIn',
  'sleepGoal',
  'history',
  'server',
  'start',
  'ready',
] as const;

/**
 * The steps the web has. The rest needs the phone (its health store, where its data lives) or
 * only says something.
 */
export type SetupStep = Exclude<
  (typeof APP_STEPS)[number],
  'welcome' | 'connect' | 'server' | 'ready'
>;

/** The steps for what the lifter wants from Sore Today, as the app orders them. */
export function setupSteps(outcome: FocusOutcome): SetupStep[] {
  return [
    'focus',
    ...(outcome === 'wellness' ? [] : (['goal', 'experience', 'days', 'place'] as const)),
    ...(outcome === 'workouts' ? [] : (['checkIn'] as const)),
    ...(outcome === 'wellness' ? (['sleepGoal'] as const) : (['history', 'start'] as const)),
  ];
}

/**
 * Where a first start left at `name` opens: at that step, or at the next one the web has when it
 * was left in the app at a step only the app has.
 */
export function resumeStep(name: string | null, outcome: FocusOutcome): SetupStep {
  const steps = setupSteps(outcome);
  const at = APP_STEPS.findIndex((step) => step === name);
  return steps.find((step) => APP_STEPS.indexOf(step) >= at) ?? steps.at(-1)!;
}

/** The step before and after; null at either end. */
export function around(steps: readonly SetupStep[], step: SetupStep) {
  const at = steps.indexOf(step);
  return { back: steps[at - 1] ?? null, next: steps[at + 1] ?? null, number: at + 1 };
}
