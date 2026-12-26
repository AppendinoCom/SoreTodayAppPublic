import type { LifterCalendar } from '../calendar/lifter-calendar.js';
import {
  afterLiftingModality,
  chooseModality,
  gymMachineFor,
  preferredAmong,
  suitedTo,
  type ChoiceContext,
} from '../cardio/choice.js';
import type { CardioActivity } from '../cardio/log.js';
import { isRunning, type ModalityId } from '../cardio/modality.js';
import { plansCardio, type CardioPrefs, type TrainingGoal } from '../cardio/prefs.js';
import { isHardType, type SessionType } from '../cardio/template.js';
import { weekCardioTarget, weeklyMix, weekProgress } from '../cardio/week.js';
import type { WeekKind } from '../plan/week-kind.js';
import type { PlanReason } from './item.js';

/** The cardio the rest of the week still needs (the app's `cardio_needs.dart`). */

/** One cardio session the week still needs, before it has a day. */
export interface CardioNeed {
  type: SessionType;
  minutes: number;
  /** What to do it on, on a day of its own. */
  modality: ModalityId;
  /** The gym machine to do it on instead on a day with lifting; null keeps `modality`. */
  inGym: ModalityId | null;
  zone: number;
  reason: PlanReason;
  /** A block right after the lifting of its day, not a session of its own. */
  afterLifting: boolean;
}

export const isHardNeed = (need: CardioNeed): boolean => isHardType(need.type);

export interface CardioBudget {
  /** The target less what this week already did. */
  minutesLeft: number;
  /** A block after lifting, an easy and a hard session of their own; null when off. */
  afterLifting: CardioNeed | null;
  easy: CardioNeed | null;
  hard: CardioNeed | null;
  /** Hard sessions of their own the week still has. */
  hardCount: number;
}

export const NO_CARDIO: CardioBudget = {
  minutesLeft: 0,
  afterLifting: null,
  easy: null,
  hard: null,
  hardCount: 0,
};

/** Most minutes of an easy session for a lifting-first goal, and of a HIIT session. */
const LIFTING_FIRST_MINUTES = 45;
const HIIT_MINUTES = 25;

const ZONES: Readonly<Record<SessionType, number>> = {
  recoveryWalk: 1,
  easy: 2,
  long: 2,
  runWalk: 2,
  tempo: 3,
  intervals: 4,
  hills: 4,
  hiit: 4,
};

export interface CardioBudgetInput {
  prefs: CardioPrefs;
  goal: TrainingGoal;
  history: readonly CardioActivity[];
  now: Date;
  today: string;
  calendar: LifterCalendar;
  /** What the place allows; what the lifter does not do is left out here. */
  available: ReadonlySet<ModalityId>;
  weekKind: WeekKind;
}

const isLiftingFirst = (goal: TrainingGoal): boolean =>
  goal === 'buildMuscle' || goal === 'getStronger';

function needOf(
  context: ChoiceContext,
  type: SessionType,
  minutes: number,
  reason: PlanReason,
): CardioNeed {
  const { prefs, available } = context;
  const preferred = preferredAmong(prefs, prefs.standalone, available);
  const modality =
    preferred !== null && suitedTo(type).includes(preferred)
      ? preferred
      : chooseModality(type, context);
  return {
    type,
    minutes,
    modality,
    inGym: gymMachineFor(type, context, modality),
    zone: ZONES[type],
    reason,
    afterLifting: false,
  };
}

/** Short HIIT without running, else intervals and tempo in turn by the hard ones done before. */
function hardNeed(context: ChoiceContext): CardioNeed {
  const { prefs, available, history } = context;
  const { minutes } = prefs.standalone;
  if (![...available].some(isRunning) || prefs.focus === 'beginner')
    return needOf(context, 'hiit', Math.min(minutes, HIIT_MINUTES), 'hardSession');
  const hardBefore = history.filter((activity) => activity.isHard).length;
  return needOf(context, hardBefore % 2 === 0 ? 'intervals' : 'tempo', minutes, 'hardSession');
}

function easyReason(goal: TrainingGoal, isEasyWeek: boolean): PlanReason {
  if (isEasyWeek) return 'easyWeek';
  return isLiftingFirst(goal) ? 'zone2Support' : 'zone2Base';
}

const blockNeed = (prefs: CardioPrefs, available: ReadonlySet<ModalityId>): CardioNeed => ({
  type: 'easy',
  minutes: prefs.afterLifting.minutes,
  modality: afterLiftingModality(prefs, available),
  inGym: null,
  zone: 2,
  reason: 'afterLifting',
  afterLifting: true,
});

/**
 * What is left of the week's cardio target, and what to fill it with. A deload week has a quarter
 * less; an intro or deload week, and lifting-first goals, have no hard sessions.
 */
export function cardioBudget(input: CardioBudgetInput): CardioBudget {
  const { prefs, goal, history, now, today, calendar, weekKind } = input;
  if (!plansCardio(prefs)) return NO_CARDIO;
  const available = new Set([...input.available].filter((id) => !prefs.skipped.includes(id)));
  const mix = weeklyMix({ prefs, goal, history, today, calendar });
  const progress = weekProgress(history, today, calendar);
  const context: ChoiceContext = { now, available, prefs, history };
  const isEasyWeek = weekKind !== 'normal';
  const hardLeft = Math.max(0, mix.hard - progress.hardDone);
  const isOn = prefs.standalone.on;
  const hardCount = !isOn || isLiftingFirst(goal) || isEasyWeek ? 0 : hardLeft;
  const length = isLiftingFirst(goal)
    ? Math.min(prefs.standalone.minutes, LIFTING_FIRST_MINUTES)
    : prefs.standalone.minutes;
  return {
    minutesLeft: Math.max(0, (weekCardioTarget(prefs, weekKind) ?? 0) - progress.minutesDone),
    afterLifting: prefs.afterLifting.on ? blockNeed(prefs, available) : null,
    easy: isOn ? needOf(context, 'easy', length, easyReason(goal, isEasyWeek)) : null,
    hard: hardCount > 0 ? hardNeed(context) : null,
    hardCount,
  };
}
