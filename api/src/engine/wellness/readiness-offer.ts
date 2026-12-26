import { isRecord } from '../plan/program-day.js';
import {
  READINESS_CHOICES,
  READINESS_LEVELS,
  type ReadinessChoice,
  type ReadinessLevel,
} from './readiness-plan.js';

/**
 * Whether the day's Readiness asks about the plan, what it offers and what the lifter's answer is
 * worth later in the day (the app's `readiness_offer.dart` and `withTodaysOffer`,
 * docs/wellness/READINESS_PLAN.md 11.3). The level itself is the phone's: it comes with the day's
 * snapshot, never worked out here.
 */

export const READINESS_CONFIDENCES = ['noScore', 'checkInOnly', 'learning', 'full'] as const;
export type ReadinessConfidence = (typeof READINESS_CONFIDENCES)[number];

export const OFFER_KINDS = ['hold', 'lighter', 'restFirst', 'cardio'] as const;
export type OfferKind = (typeof OFFER_KINDS)[number];

/** What the phone says the morning asks of the plan. */
export interface DayLevel {
  level: ReadinessLevel;
  /** *Rest today* comes first: low two days running, or body signals off. */
  restFirst: boolean;
  confidence: ReadinessConfidence;
}

/** A day without Readiness, or one the phone has not said a level of: it asks nothing. */
export const NO_LEVEL: DayLevel = { level: 'asPlanned', restFirst: false, confidence: 'noScore' };

const oneOf = <T extends string>(values: readonly T[], value: unknown): T | undefined =>
  values.find((each) => each === value);

/** The level in the day's snapshot (`scores.readinessDetails`). */
export function dayLevelOf(scores: Readonly<Record<string, unknown>> | null): DayLevel {
  const details = scores?.['readinessDetails'];
  if (!isRecord(details) || typeof scores?.['readiness'] !== 'number') return NO_LEVEL;
  const level = oneOf(READINESS_LEVELS, details['level']);
  const confidence = oneOf(READINESS_CONFIDENCES, details['confidence']);
  if (level === undefined || confidence === undefined) return NO_LEVEL;
  return { level, confidence, restFirst: details['restFirst'] === true };
}

/** A day's answer as the app stores it. */
export interface DayAnswer {
  level: ReadinessLevel;
  choice: ReadinessChoice;
  restFirst: boolean;
  /** About the day's cardio alone: it never cuts a lift. */
  cardioOnly: boolean;
  auto: boolean;
  /** It reached a workout of the day, so a second one is as usual. */
  applied: boolean;
  /** The workout it reached; null when the device that applied it did not say. */
  appliedTo: string | null;
  band: string | null;
  score: number | null;
}

/** The answer in a stored value; null when it is not one. */
export function dayAnswerOf(value: unknown): DayAnswer | null {
  if (!isRecord(value)) return null;
  const level = oneOf(READINESS_LEVELS, value['level']);
  const choice = oneOf(READINESS_CHOICES, value['choice']);
  if (level === undefined || choice === undefined) return null;
  const { band, score, appliedTo } = value;
  return {
    ...{ level, choice },
    restFirst: value['restFirst'] === true,
    cardioOnly: value['cardioOnly'] === true,
    auto: value['auto'] === true,
    applied: value['applied'] === true,
    appliedTo: typeof appliedTo === 'string' ? appliedTo : null,
    band: typeof band === 'string' ? band : null,
    score: typeof score === 'number' ? Math.round(score) : null,
  };
}

/** Whether a workout used the answer up: one thrown away since gives it back to the next one. */
export const isUsedUp = (
  { applied, appliedTo }: Pick<DayAnswer, 'applied' | 'appliedTo'>,
  workoutIds: ReadonlySet<string>,
): boolean => applied && (appliedTo === null || workoutIds.has(appliedTo));

/** What is still to do today. */
export interface StillPlanned {
  lifting: boolean;
  cardio: boolean;
}

export interface OfferInput extends DayLevel {
  planned: StillPlanned;
  /** *Readiness adjusts your training*, with Wellness and its scores on. */
  adjusts: boolean;
  /** A workout of today was started: the day's answer stays as it is. */
  started: boolean;
  /** What was answered, with the level it was offered at. */
  answer: { level: ReadinessLevel; restFirst: boolean } | null;
}

export interface DayOffer {
  /** Null when nothing is asked. */
  offer: OfferKind | null;
  /** The answer counts still; a stronger level since asks again. */
  stands: boolean;
  /** Taken back, the answer would be asked for again. */
  canChange: boolean;
}

/** The buttons of each offer, the main one first. */
export const CHOICES: Readonly<Record<OfferKind, readonly ReadinessChoice[]>> = {
  hold: ['hold', 'asPlanned'],
  lighter: ['lighter', 'move', 'asPlanned'],
  restFirst: ['rest', 'lighter', 'move', 'asPlanned'],
  cardio: ['lighter', 'move', 'asPlanned'],
};

const STRENGTH: Readonly<Record<ReadinessLevel, number>> = { asPlanned: 0, hold: 2, lighter: 4 };
const strengthOf = ({ level, restFirst }: Pick<DayLevel, 'level' | 'restFirst'>): number =>
  STRENGTH[level] + (restFirst ? 1 : 0);

/** What a level asks with this still planned; null when it has nothing to ask. */
function kindOf({ level, restFirst }: DayLevel, planned: StillPlanned): OfferKind | null {
  if (level === 'asPlanned') return null;
  // With only cardio planned there are no weights to keep.
  if (level === 'hold') return planned.lifting ? 'hold' : null;
  if (planned.lifting) return restFirst ? 'restFirst' : 'lighter';
  return planned.cardio ? 'cardio' : null;
}

export function dayOffer(input: OfferInput): DayOffer {
  const { planned, adjusts, started, answer } = input;
  const due = adjusts && !started ? kindOf(input, planned) : null;
  // A milder level never takes an answer back.
  const stands = answer !== null && (started || strengthOf(input) <= strengthOf(answer));
  return { offer: stands ? null : due, stands, canChange: stands && due !== null };
}

/** What the day applies by itself as a workout starts; null when it asks, or has nothing to do. */
export function choiceOnItsOwn(
  day: DayLevel,
  workout: StillPlanned,
  { adjusts, onItsOwn }: { adjusts: boolean; onItsOwn: boolean },
): 'hold' | 'lighter' | null {
  if (!adjusts || !onItsOwn || day.confidence !== 'full') return null;
  const kind = kindOf(day, workout);
  if (kind === null) return null;
  return kind === 'hold' ? 'hold' : 'lighter';
}
