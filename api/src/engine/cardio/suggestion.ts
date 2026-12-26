import { localDay, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { addDays } from '../plan/week-plan.js';
import { afterLiftingModality, chooseModality, suitedTo } from './choice.js';
import type { CardioActivity } from './log.js';
import { isRunning, modalityOf, type ModalityId } from './modality.js';
import { trainingPaces, type TrainingPaces } from './paces.js';
import { plansCardio, type CardioPrefs, type TrainingGoal } from './prefs.js';
import type { CardioSegment } from './segment.js';
import { afterLiftingSegments, LAST_RUN_WALK_STAGE, plannedSegments } from './session.js';
import { isHardType, type SessionType } from './template.js';
import { weeklyMix, weekProgress, type CardioMix, type CardioWeekProgress } from './week.js';

/**
 * The cardio the app would do today and why (the app's `cardio_suggestion.dart`,
 * `planned_suggestion.dart` and `after_lifting.dart`). Pinned by `fixtures/cardio-today.json`.
 */

/** Legs below this freshness get no hard or long session. */
const TIRED_LEGS = 0.6;
/** Legs below this get only a recovery session. */
const SPENT_LEGS = 0.35;
/** No block after lifting shorter than this. */
const LEAST_AFTER_LIFTING = 8;
/** What a short easy session is of the usual one, and at least. */
const SHORT_SHARE = 0.66;
const LEAST_SHORT = 15;

/** Why the session is the one it is. */
export const SUGGESTION_REASONS = [
  'hardDue',
  'easyDue',
  'afterLifting',
  'legsTired',
  'afterHardDay',
  'weekDone',
  'runWalkStep',
  'easyAfterToday',
  'easyForReadiness',
  'beforeKey',
  'planned',
] as const;
export type SuggestionReason = (typeof SUGGESTION_REASONS)[number];

export interface SuggestionContext {
  now: Date;
  calendar: LifterCalendar;
  /** What the lifter does and can do where they are. */
  available: ReadonlySet<ModalityId>;
  prefs: CardioPrefs;
  goal: TrainingGoal;
  /** Cardio done before, oldest first. */
  history: readonly CardioActivity[];
  /** The least fresh leg muscle, 0 to 1. */
  legFreshness: number;
  /** Something that matters needs the legs within two days. */
  legsNeededSoon: boolean;
}

export interface SessionSuggestion {
  type: SessionType;
  modality: ModalityId;
  segments: CardioSegment[];
  reason: SuggestionReason;
  /** The paces its targets came from; null when it goes by effort. */
  paces: TrainingPaces | null;
}

/** How a day is eased: after something tiring today, or for the day's Readiness. */
export interface Easing {
  easyOnly: boolean;
  forReadiness: boolean;
}
export const AS_USUAL: Easing = { easyOnly: false, forReadiness: false };

export interface CardioStanding {
  mix: CardioMix;
  progress: CardioWeekProgress;
  easyLeft: number;
  hardLeft: number;
  minutesLeft: number;
}

/** The week of the moment: what it is made of and what is left of it. */
export function standingOf(context: SuggestionContext): CardioStanding {
  const { prefs, goal, history, calendar, now } = context;
  const today = localDay(now, calendar);
  const mix = weeklyMix({ prefs, goal, history, today, calendar });
  const progress = weekProgress(history, today, calendar);
  return {
    ...{ mix, progress },
    easyLeft: Math.max(0, mix.easy - progress.easyDone),
    hardLeft: Math.max(0, mix.hard - progress.hardDone),
    minutesLeft: Math.max(0, mix.minutes - progress.minutesDone),
  };
}

const minutesOf = ({ standalone, afterLifting }: CardioPrefs): number =>
  standalone.on || !afterLifting.on ? standalone.minutes : afterLifting.minutes;

const shortOf = (prefs: CardioPrefs): number =>
  Math.max(LEAST_SHORT, Math.round(minutesOf(prefs) * SHORT_SHARE));

function doneYesterday({ history, now, calendar }: SuggestionContext): CardioActivity[] {
  const yesterday = addDays(localDay(now, calendar), -1);
  return history.filter(({ at }) => localDay(at, calendar) === yesterday);
}

interface DayPlan {
  type: SessionType;
  reason: SuggestionReason;
  minutes: number;
}

/**
 * Lifting-first and fat-loss goals take short machine HIIT; runners take turns between intervals
 * and tempo, with hills in every third hard session of a keep-fit week.
 */
function hardType({ prefs, goal, available, history }: SuggestionContext): SessionType {
  const canRun = [...available].some(isRunning);
  const isLiftingFirst = goal === 'buildMuscle' || goal === 'getStronger';
  if (isLiftingFirst || (!canRun && goal === 'loseFat')) return 'hiit';
  const hardDone = history.filter(({ isHard }) => isHard).length;
  if (prefs.focus === 'keepFit' && hardDone % 3 === 2) return 'hills';
  return hardDone % 2 === 0 ? 'intervals' : 'tempo';
}

/** A beginner's next run with walks, or a walk after a run and on tired legs. */
function beginnersDay(context: SuggestionContext): DayPlan {
  const { prefs, legFreshness } = context;
  const ranYesterday = doneYesterday(context).some(({ modality }) => isRunning(modality));
  return ranYesterday || legFreshness < TIRED_LEGS
    ? { type: 'recoveryWalk', reason: 'afterHardDay', minutes: shortOf(prefs) }
    : { type: 'runWalk', reason: 'runWalkStep', minutes: minutesOf(prefs) };
}

function dayPlan(context: SuggestionContext, week: CardioStanding): DayPlan {
  const { prefs, legFreshness, legsNeededSoon } = context;
  const short = shortOf(prefs);
  if (legFreshness < SPENT_LEGS)
    return { type: 'recoveryWalk', reason: 'legsTired', minutes: short };
  if (legsNeededSoon) return { type: 'easy', reason: 'beforeKey', minutes: short };
  if (prefs.focus === 'beginner') return beginnersDay(context);
  if (week.minutesLeft === 0) return { type: 'easy', reason: 'weekDone', minutes: short };
  const isFresh = legFreshness >= TIRED_LEGS;
  const wasHard = doneYesterday(context).some(({ isHard }) => isHard);
  if (week.hardLeft > 0 && isFresh && !wasHard)
    return { type: hardType(context), reason: 'hardDue', minutes: minutesOf(prefs) };
  const { easy, sessionMinutes } = week.mix;
  return {
    type: 'easy',
    reason: !isFresh ? 'legsTired' : wasHard ? 'afterHardDay' : 'easyDue',
    minutes: easy === 0 || sessionMinutes === 0 ? minutesOf(prefs) : sessionMinutes,
  };
}

const isDemanding = (type: SessionType): boolean => isHardType(type) || type === 'long';

/** The session made fit for the activity the lifter picked: hard becomes intervals, else easy. */
export function typeFor(modality: ModalityId, type: SessionType): SessionType {
  if (suitedTo(type).includes(modality)) return type;
  return isHardType(type) && suitedTo('intervals').includes(modality) ? 'intervals' : 'easy';
}

/** One stage for every two runs of at least 20 minutes, so each step is done twice. */
const runWalkStage = (history: readonly CardioActivity[]): number =>
  Math.min(
    LAST_RUN_WALK_STAGE,
    Math.floor(
      history.filter(({ modality, seconds }) => isRunning(modality) && seconds >= 1200).length / 2,
    ),
  );

function laidOut(
  { prefs, history, now }: SuggestionContext,
  { type, reason, minutes }: DayPlan,
  modality: ModalityId,
  stage = 0,
): SessionSuggestion {
  const paces =
    modalityOf(modality).paceStyle === 'none' ? null : trainingPaces(modality, history, now);
  const segments = plannedSegments(type, modality, minutes, {
    ...{ hard: paces?.hard ?? null, focus: prefs.focus, runWalkStage: stage },
  });
  return { type, modality, segments, reason, paces };
}

/**
 * Hard when one is due and neither the legs nor yesterday stand in the way, else easy. An eased
 * day turns a hard or long session into a short easy one. `on` is the activity picked by hand.
 */
export function suggestCardio(
  context: SuggestionContext,
  { easyOnly, forReadiness }: Easing = AS_USUAL,
  on: ModalityId | null = null,
): SessionSuggestion {
  const usual = dayPlan(context, standingOf(context));
  const planned: DayPlan =
    easyOnly && isDemanding(usual.type)
      ? {
          type: 'easy',
          reason: forReadiness ? 'easyForReadiness' : 'easyAfterToday',
          minutes: shortOf(context.prefs),
        }
      : usual;
  const plan = on === null ? planned : { ...planned, type: typeFor(on, planned.type) };
  const modality =
    on ??
    chooseModality(plan.type, {
      ...context,
      sparesLegs: context.legFreshness < TIRED_LEGS || context.legsNeededSoon,
      avoid: doneYesterday(context).at(-1)?.modality ?? null,
    });
  return laidOut(context, plan, modality, runWalkStage(context.history));
}

/** The cardio of the lifter's own plan for today: on an eased day a hard or long one goes easy. */
export function suggestPlanned(
  context: SuggestionContext,
  planned: { type: SessionType; modality: ModalityId; minutes: number },
  easyOnly: boolean,
): SessionSuggestion {
  const type = easyOnly && isDemanding(planned.type) ? 'easy' : planned.type;
  return laidOut(context, { type, reason: 'planned', minutes: planned.minutes }, planned.modality);
}

/** The easy block after today's lifting; null when it is off or the week's target is met. */
export function suggestAfterLifting(context: SuggestionContext): SessionSuggestion | null {
  const { prefs, available } = context;
  const { minutesLeft } = standingOf(context);
  if (!plansCardio(prefs) || !prefs.afterLifting.on || minutesLeft === 0) return null;
  const minutes = Math.min(prefs.afterLifting.minutes, Math.max(LEAST_AFTER_LIFTING, minutesLeft));
  return {
    ...{ type: 'easy', modality: afterLiftingModality(prefs, available) },
    ...{ segments: afterLiftingSegments(minutes), reason: 'afterLifting', paces: null },
  };
}
