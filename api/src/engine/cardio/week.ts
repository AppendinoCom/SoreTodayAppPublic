import { localWeekStart, type LifterCalendar } from '../calendar/lifter-calendar.js';
import type { WeekKind } from '../plan/week-kind.js';
import { addDays } from '../plan/week-plan.js';
import type { CardioActivity } from './log.js';
import type { ModalityId } from './modality.js';
import { plansCardio, type CardioPrefs, type TrainingGoal } from './prefs.js';
import { weekOfActivity } from './stats.js';

/** The lifter's cardio week: what it is made of and how far it is (the app's `weekly_mix.dart`). */

export interface CardioMix {
  /** Sessions of their own, easy and hard. */
  easy: number;
  hard: number;
  /** The week's target; 0 when no cardio is planned. */
  minutes: number;
  /** The share of `minutes` the blocks after lifting are counted on. */
  afterLiftingMinutes: number;
  /** Minutes of one session of its own. */
  sessionMinutes: number;
  /** Weeks in a row with cardio before this one, up to 12. */
  weeksBefore: number;
  /** A first week of cardio, or the first after two without: easy sessions only. */
  isEasyStart: boolean;
}

export interface CardioWeekProgress {
  easyDone: number;
  hardDone: number;
  /** Every minute of cardio of the week, blocks after lifting included. */
  minutesDone: number;
  metersDone: number;
}

export interface CardioWeekInput {
  prefs: CardioPrefs;
  goal: TrainingGoal;
  history: readonly CardioActivity[];
  /** The lifter's calendar day. */
  today: string;
  calendar: LifterCalendar;
}

/** Lifting days a week the mix counts on. */
const USUAL_LIFTING_DAYS = 3;
const MOST_WEEKS = 12;
/** Weeks without cardio before a week starts easy again. */
const BREAK_WEEKS = 2;

const isLiftingFirst = (goal: TrainingGoal): boolean =>
  goal === 'buildMuscle' || goal === 'getStronger';

function hardSessions(prefs: CardioPrefs, goal: TrainingGoal, sessions: number): number {
  if (prefs.focus === 'beginner' || sessions < 2) return 0;
  if (isLiftingFirst(goal)) return sessions >= 3 ? 1 : 0;
  const isRacing = prefs.focus === 'fiveK' || prefs.focus === 'tenK';
  if (isRacing || goal === 'loseFat') return sessions >= 4 ? 2 : 1;
  return 1;
}

function weeksBefore(weeks: ReadonlySet<string>, thisWeek: string): number {
  let streak = 0;
  while (streak < MOST_WEEKS && weeks.has(addDays(thisWeek, -7 * (streak + 1)))) streak += 1;
  return streak;
}

/**
 * The target is the lifter's; the blocks after lifting take their share first, the rest is
 * sessions of their own. Hard ones only among those, never in a first week or after a break.
 */
export function weeklyMix({ prefs, goal, history, today, calendar }: CardioWeekInput): CardioMix {
  const minutes = plansCardio(prefs) ? prefs.weeklyMinutes : 0;
  const { afterLifting, standalone } = prefs;
  const after = afterLifting.on ? Math.min(minutes, USUAL_LIFTING_DAYS * afterLifting.minutes) : 0;
  const left = minutes - after;
  const sessions =
    !standalone.on || left <= 0 ? 0 : Math.max(1, Math.round(left / standalone.minutes));
  const thisWeek = localWeekStart(today, calendar);
  const weeks = new Set(history.map((activity) => weekOfActivity(activity, calendar)));
  const isEasyStart = !Array.from({ length: BREAK_WEEKS }, (_, i) =>
    addDays(thisWeek, -7 * (i + 1)),
  ).some((week) => weeks.has(week));
  const hard = isEasyStart ? 0 : Math.min(sessions, hardSessions(prefs, goal, sessions));
  return {
    easy: sessions - hard,
    hard,
    minutes,
    afterLiftingMinutes: after,
    sessionMinutes: standalone.minutes,
    weeksBefore: weeksBefore(weeks, thisWeek),
    isEasyStart,
  };
}

/** What the week of `today` did so far. */
export function weekProgress(
  history: readonly CardioActivity[],
  today: string,
  calendar: LifterCalendar,
): CardioWeekProgress {
  const thisWeek = localWeekStart(today, calendar);
  const own = history.filter((activity) => weekOfActivity(activity, calendar) === thisWeek);
  const hardDone = own.filter((activity) => activity.isHard).length;
  return {
    easyDone: own.length - hardDone,
    hardDone,
    minutesDone: Math.round(own.reduce((sum, activity) => sum + activity.seconds, 0) / 60),
    metersDone: own.reduce((sum, activity) => sum + activity.meters, 0),
  };
}

/** The week's target in minutes, a quarter less in a deload week; null when none is planned. */
export function weekCardioTarget(prefs: CardioPrefs, weekKind: WeekKind): number | null {
  if (!plansCardio(prefs)) return null;
  return Math.round(prefs.weeklyMinutes * (weekKind === 'deload' ? 0.75 : 1));
}

/** A session of its own under this many minutes is not worth a day (`minStandaloneMinutes`). */
const LEAST_SESSION = 20;

export interface CardioSuggestion {
  activity: ModalityId | null;
  minutes: number;
  effort: 'easy' | 'hard';
}

/**
 * The next session of its own that fills what is left of the week: of the usual length, hard while
 * the week still lacks a hard one; null when nothing worth a session is left or those are off.
 */
export function nextSession(
  prefs: CardioPrefs,
  mix: CardioMix,
  progress: CardioWeekProgress,
  leftMinutes: number,
): CardioSuggestion | null {
  if (!prefs.standalone.on || leftMinutes < LEAST_SESSION) return null;
  return {
    activity: prefs.standalone.activity,
    minutes: Math.min(leftMinutes, prefs.standalone.minutes),
    effort: progress.hardDone < mix.hard ? 'hard' : 'easy',
  };
}
