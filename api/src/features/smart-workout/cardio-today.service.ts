import { availableModalities } from '../../engine/cardio/choice.js';
import { guideParts } from '../../engine/cardio/guide.js';
import { MODALITIES, modalityOf, type ModalityId } from '../../engine/cardio/modality.js';
import { builtBlocksOf, cardioMinutesOf } from '../../engine/cardio/planned-item.js';
import { plansCardio } from '../../engine/cardio/prefs.js';
import { segmentsOfBlocks } from '../../engine/cardio/block.js';
import { segmentSeconds } from '../../engine/cardio/segment.js';
import { plannedSegmentsOf } from '../../engine/cardio/slot.js';
import {
  AS_USUAL,
  standingOf,
  suggestAfterLifting,
  suggestCardio,
  suggestPlanned,
  type SessionSuggestion,
  type SuggestionContext,
} from '../../engine/cardio/suggestion.js';
import { cardioAdvice, type CardioAdvice } from '../../engine/generator/cardio-advice.js';
import { morningOf } from '../../engine/generator/smart-day.js';
import { isLighterDay } from '../../engine/generator/smart-settings.js';
import { freshnessFrom, muscleRecovery } from '../../engine/stats/recovery.js';
import { partOf } from '../../engine/week-planner/demand.js';
import {
  cardioOf,
  isAfterLifting,
  isProtected,
  isSkipped,
  type PlanItem,
} from '../../engine/week-planner/item.js';
import { isProtecting } from '../../engine/week-planner/proposals.js';
import type {
  CardioTodayJson,
  CardioTodayWish,
  SuggestedCardioJson,
} from './cardio-today.schemas.js';
import { readFacts, type SmartDeps, type SmartFacts } from './smart-facts.js';
import { doneToday, plannedView } from './smart-view.js';

/** The cardio of today (the app's Cardio screen): whether it is still needed, what and why. */
export interface CardioTodayService {
  today(userId: string, wish: CardioTodayWish): Promise<CardioTodayJson>;
}

/** The legs that carry most cardio. */
const LEGS = ['Quads', 'Hamstrings', 'Glutes', 'Calves'];

/** What a suggestion is made from, with what the gym has as well as what may be suggested. */
interface Basis {
  facts: SmartFacts;
  context: SuggestionContext;
  /** Everything the gym allows, what the lifter does not usually do included. */
  atGym: ReadonlySet<ModalityId>;
  /** Picked by hand. */
  on: ModalityId | null;
}

/** Whether a key activity or a race on the legs is within its protected days from today. */
const needsLegsSoon = ({ stored, upcoming, today }: SmartFacts): boolean =>
  [...stored, ...upcoming].some(
    (item) =>
      isProtected(item) && !isSkipped(item) && partOf(item) === 'legs' && isProtecting(item, today),
  );

function basisOf(facts: SmartFacts, { activity }: CardioTodayWish): Basis {
  const { now, calendar, cardioPrefs: prefs, cardio: history, settings } = facts;
  const atGym = availableModalities(facts.gyms.now?.equipment ?? null);
  const freshnessOf = freshnessFrom(muscleRecovery(facts.workouts, facts.infoOf, now));
  return {
    ...{ facts, atGym, on: activity !== undefined && atGym.has(activity) ? activity : null },
    context: {
      ...{ now, calendar, prefs, history, goal: settings.profile.goal },
      available: new Set([...atGym].filter((id) => !prefs.skipped.includes(id))),
      legFreshness: Math.min(...LEGS.map(freshnessOf)),
      legsNeededSoon: false,
    },
  };
}

function adviceFor({ facts, context }: Basis): CardioAdvice {
  const { training, today, upcoming, isAccepted, cardioPrefs: prefs, rawSettings } = facts;
  const { easyLeft, hardLeft, minutesLeft } = standingOf(context);
  return cardioAdvice(training, {
    ...{ today, upcoming, leftToday: facts.cardioLeft.length },
    sessionsLeft: isAccepted ? 0 : easyLeft + hardLeft,
    afterLiftingDue: plansCardio(prefs) && prefs.afterLifting.on && minutesLeft > 0,
    isLighter: isLighterDay(rawSettings, today),
  });
}

/** Whether today's cardio is the block after lifting: the advice says so, or the plan has no other. */
function isBlockToday({ stored, today }: SmartFacts, { reason }: CardioAdvice): boolean {
  if (reason === 'afterLifting') return true;
  const items = stored.filter(({ day, kind }) => day === today && kind === 'cardio');
  return reason === 'plannedToday' && items.length > 0 && items.every(isAfterLifting);
}

/** The plan's item as today's session: as it was built, else laid out at the lifter's paces. */
function fromPlan(
  { context }: Basis,
  { document }: PlanItem,
  planned: NonNullable<ReturnType<typeof cardioOf>>,
  easyOnly: boolean,
): SessionSuggestion {
  const minutes = cardioMinutesOf(document) || context.prefs.standalone.minutes;
  const laidOut = suggestPlanned(context, { ...planned, minutes }, easyOnly);
  const built = laidOut.type === planned.type ? builtBlocksOf(document) : null;
  return built === null ? laidOut : { ...laidOut, segments: segmentsOfBlocks(built), paces: null };
}

/** The session for today while cardio is still needed. */
function forToday(basis: Basis, advice: CardioAdvice): SessionSuggestion {
  const { facts, context, on } = basis;
  if (on === null && isBlockToday(facts, advice)) {
    const block = suggestAfterLifting(context);
    if (block !== null) return block;
  }
  const { easyOnly } = advice.easing;
  const item = facts.cardioLeft.find((each) => cardioOf(each) !== null && !isAfterLifting(each));
  const planned = item && cardioOf(item);
  if (on === null && advice.reason === 'plannedToday' && item && planned)
    return fromPlan(basis, item, planned, easyOnly);
  const asUsual = { ...context, legsNeededSoon: needsLegsSoon(facts) };
  return suggestCardio(easyOnly ? context : asUsual, advice.easing, on);
}

function suggestedView(suggestion: SessionSuggestion, day: string): SuggestedCardioJson {
  const { type, modality, reason, segments, paces } = suggestion;
  const seconds = segments.reduce((sum, segment) => sum + segmentSeconds(segment), 0);
  return {
    ...{ day, type, activity: modality, reason, is_optional: reason === 'weekDone' },
    paces: paces === null ? null : paces.isOwn ? 'own' : 'beginner',
    ...{ minutes: Math.round(seconds / 60), run_walk: type === 'runWalk' },
    ...{
      parts: guideParts(segments),
      segments: plannedSegmentsOf(segments).map((segment) => ({ ...segment })),
    },
  };
}

/** What there is to do, by whether today is covered. */
function sessionsOf(
  basis: Basis,
  advice: CardioAdvice,
): Pick<CardioTodayJson, 'suggestion' | 'more_today' | 'next'> {
  const { facts, context, on } = basis;
  const { today, calendar } = facts;
  const none = { suggestion: null, more_today: null, next: null };
  if (advice.reason === 'inProgress') return none;
  if (advice.day === today)
    return { ...none, suggestion: suggestedView(forToday(basis, advice), today) };
  // As it will look on that morning: today counts as the day before then.
  const thatDay = { ...context, now: morningOf(advice.day, calendar) };
  return {
    ...none,
    more_today: suggestedView(suggestCardio(context, advice.easing, on), today),
    next: suggestedView(suggestCardio(thatDay, AS_USUAL, on), advice.day),
  };
}

const GROUPS = ['at_gym', 'no_equipment', 'elsewhere', 'skipped'] as const;

/** Every activity, those done last first in their group (the app's `activityOptions`). */
function activitiesOf({ facts, atGym }: Basis): CardioTodayJson['activities'] {
  const { cardio, cardioPrefs: prefs, gyms } = facts;
  const recent = [...new Set(cardio.map(({ modality }) => modality).toReversed())];
  const rank = (id: ModalityId) => (recent.includes(id) ? recent.indexOf(id) : recent.length);
  const groupOf = (id: ModalityId): (typeof GROUPS)[number] => {
    if (prefs.skipped.includes(id)) return 'skipped';
    const { equipment } = modalityOf(id);
    if (equipment.length === 0) return 'no_equipment';
    const items = gyms.now?.equipment;
    return items === undefined || equipment.some((key) => items.includes(key))
      ? 'at_gym'
      : 'elsewhere';
  };
  return MODALITIES.map(({ id }) => ({
    ...{ activity: id, group: groupOf(id), can_suggest: atGym.has(id) },
  })).toSorted(
    (a, b) =>
      GROUPS.indexOf(a.group) - GROUPS.indexOf(b.group) || rank(a.activity) - rank(b.activity),
  );
}

export function createCardioTodayService(deps: SmartDeps): CardioTodayService {
  return {
    today: (userId, wish) =>
      deps.scope(userId, async (trx) => {
        const facts = await readFacts(deps, trx, wish.today);
        const basis = basisOf(facts, wish);
        const advice = adviceFor(basis);
        const { day, reason, continueId, planned, easing } = advice;
        return {
          today: facts.today,
          advice: {
            ...{ day, reason, workout_id: continueId, done_today: doneToday(facts) },
            planned: planned === null ? null : plannedView(planned),
            ...{ easy_only: easing.easyOnly, for_readiness: easing.forReadiness },
          },
          ...sessionsOf(basis, advice),
          activities: activitiesOf(basis),
        };
      }),
  };
}
