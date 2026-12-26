import type { JsonRecord } from '../plan/program-day.js';

/**
 * The ready-made plans the app comes with, as one list: full programs, programs for one muscle
 * group, folders of routines and single starter routines. The app is the reference
 * (`app/lib/domain/catalogue/plan_offer.dart`).
 */

/** What kind of plan it is; the list goes in this order. */
export const PLAN_TYPES = ['program', 'specialization', 'routines'] as const;
export type PlanType = (typeof PLAN_TYPES)[number];

/**
 * What adding it makes: `program` a program under the plan's own id, `folder` a folder of routines,
 * `starter_program` and `starter_routine` a copy of a small template.
 */
export const PLAN_FORMS = ['program', 'folder', 'starter_program', 'starter_routine'] as const;
export type PlanForm = (typeof PLAN_FORMS)[number];

export const PLAN_LEVELS = ['beginner', 'intermediate', 'advanced'] as const;
export type PlanLevel = (typeof PLAN_LEVELS)[number];

/** Whom the author wrote it for. */
export const PLAN_AUDIENCES = ['all', 'women', 'men'] as const;
export type PlanAudience = (typeof PLAN_AUDIENCES)[number];

export const PLAN_GOALS = [
  'hypertrophy',
  'powerbuilding',
  'oneLift',
  'comeback',
  'shortOnTime',
] as const;
export const PLAN_SPLITS = ['fullBody', 'upperLower', 'pushPullLegs', 'bodyPart'] as const;

/** Who may get it: everyone, or only the accounts of the owner of this server. */
export const PLAN_VISIBILITIES = ['owner', 'everyone'] as const;

export interface DayRange {
  fewest: number;
  most: number;
}

export interface PlanOffer {
  /** Unique in the catalogue. */
  id: string;
  form: PlanForm;
  type: PlanType;
  name: string;
  summary: string;
  version: string | null;
  /** 0 for a plan without weeks. */
  weekCount: number;
  /** How many days a week of the plan takes where it is not seven. */
  cycleDays: number | null;
  /** Null for a single routine, which says nothing about the week around it. */
  daysPerWeek: DayRange | null;
  /** Empty when it is not known. */
  levels: PlanLevel[];
  audience: PlanAudience;
  goals: (typeof PLAN_GOALS)[number][];
  split: (typeof PLAN_SPLITS)[number][];
  equipment: string[];
  visibility: (typeof PLAN_VISIBILITIES)[number];
  /** Ids a copy of the same program may be stored under, from before this one. */
  formerIds: string[];
  /** The plan made of this one for everyone: the same training in other words. */
  publicCopy: string | null;
  /**
   * The plan itself in the app's program format, exercises and all; of a single routine, a
   * program of one day.
   */
  program: JsonRecord;
}

/**
 * These with each plan once (`offersToShow` of the app). Where a plan is among them next to its
 * public copy, the lifter is offered the copy. One they have already stands in the place of its
 * copy: what they follow is what they find.
 */
export function plansToShow(
  offers: readonly PlanOffer[],
  isOwned: (offer: PlanOffer) => boolean,
): PlanOffer[] {
  const ids = new Set(offers.map((offer) => offer.id));
  const originals = new Map<string, PlanOffer>();
  for (const offer of offers)
    if (offer.publicCopy !== null && ids.has(offer.publicCopy))
      originals.set(offer.publicCopy, offer);
  const hidden = new Set(originals.values());
  return offers.flatMap((offer) => {
    if (hidden.has(offer)) return [];
    const original = originals.get(offer.id);
    if (original === undefined || !isOwned(original)) return [offer];
    return isOwned(offer) ? [original, offer] : [original];
  });
}

/** In the order the app lists them: by type, and within one as they come. */
export const inListOrder = (offers: readonly PlanOffer[]): PlanOffer[] =>
  PLAN_TYPES.flatMap((type) => offers.filter((offer) => offer.type === type));
