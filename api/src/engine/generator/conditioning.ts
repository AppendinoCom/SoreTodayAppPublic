import {
  afterLiftingModality,
  availableModalities,
  chooseModality,
  suitedTo,
} from '../cardio/choice.js';
import type { CardioActivity } from '../cardio/log.js';
import { isOuting, isOutdoors, modalityOf, type ModalityId } from '../cardio/modality.js';
import { hardPace, paceFor } from '../cardio/paces.js';
import { defaultPrefs, plansCardio, type CardioPrefs, type TrainingGoal } from '../cardio/prefs.js';
import type { CardioSegment, SegmentKind } from '../cardio/segment.js';
import { afterLiftingSegments } from '../cardio/session.js';
import { setsOfSegments } from '../cardio/slot.js';
import type { FreshnessOf } from '../stats/recovery.js';
import type { Focus } from '../week-planner/item.js';
import { loadOfFocus } from '../week-planner/strength-load.js';
import type { Slot } from './slots.js';
import { MIN_AFTER_LIFTING } from './today.js';

/**
 * The cardio of a Smart workout (the app's `cardio_conditioning.dart`, `cardio_finisher.dart` and
 * `after_lifting.dart`): unasked the block after lifting the lifter set, or by hand a warm-up, a
 * finisher or a zone 2 block. Done on a machine of the gym, outside only when it has none.
 */
export const BLOCK_CHOICES = ['auto', 'warmUp', 'finisher', 'zone2', 'none'] as const;
export type BlockChoice = (typeof BLOCK_CHOICES)[number];
export type BlockPlacement = Exclude<BlockChoice, 'auto' | 'none'>;

export interface ConditioningBlock {
  minutes: number;
  /** A warm-up comes before the lifting, the others after it. */
  placement: BlockPlacement;
  modality: ModalityId;
  slot: Slot;
}

/** What the block is planned from, the same for every choice. */
export interface CardioCoach {
  prefs: CardioPrefs;
  goal: TrainingGoal;
  /** The items of the gym; null rules nothing out. */
  items: readonly string[] | null;
  history: readonly CardioActivity[];
  now: Date;
  /** Minutes the week's cardio target still needs; null when unknown. */
  minutesLeft: number | null;
  /** Minutes of the block the planned week has after the day's lifting. */
  plannedMinutes: number | null;
}

export interface ConditioningRequest {
  choice: BlockChoice;
  /** The whole session, lifting included. */
  sessionMinutes: number;
  freshnessOf: FreshnessOf;
  /** What the lifting trains, when known: after leg day the block is short. */
  focus: Focus | null;
  /** On a lighter day a block after lifting is easy and at most this long. */
  easyMaxMinutes?: number;
}

export const CONDITIONING_SLOT = 'conditioning';
/** No block in a session shorter than this. */
const MIN_SESSION = 20;
/** The longest block after a leg-heavy session. */
const LEG_DAY_MINUTES = 15;
/** Legs below this freshness get no hard session. */
const TIRED_LEGS = 0.6;
const LEGS = ['Quads', 'Hamstrings', 'Glutes', 'Calves'];

const clamp = (value: number, min: number, max: number): number =>
  Math.min(max, Math.max(min, value));

interface Session {
  modality: ModalityId;
  segments: CardioSegment[];
}

const part = (kind: SegmentKind, effort: number, seconds: number): CardioSegment => ({
  seconds,
  cardio: { kind, effort },
});

/** What the gym offers and the lifter does; outside only when there is no machine. */
function placesFor({ items, prefs }: CardioCoach): Set<ModalityId> {
  const does = [...availableModalities(items)].filter((id) => !prefs.skipped.includes(id));
  const machines = does.filter((id) => !isOutdoors(id));
  return new Set(machines.length > 0 ? machines : does);
}

/** Of what suits easy work the one that spares the legs most. */
function gentlest(available: ReadonlySet<ModalityId>): ModalityId | undefined {
  const load = (id: ModalityId) => modalityOf(id).legLoad;
  return suitedTo('easy')
    .filter((id) => available.has(id))
    .toSorted((a, b) => load(a) - load(b))[0];
}

/** Five easy minutes before the lifting, eight in a long session. */
function warmUp(coach: CardioCoach, sessionMinutes: number): Session {
  const available = placesFor(coach);
  return {
    modality: gentlest(available) ?? [...available][0] ?? 'walk',
    segments: [part('warmup', 3, (sessionMinutes >= 75 ? 8 : 5) * 60)],
  };
}

/** Bursts of 20 seconds with 40 easy, then two minutes to wind down; the lifting was the warm-up. */
const bursts = (minutes: number): CardioSegment[] => [
  ...Array.from({ length: minutes - 2 }, () => [
    part('work', 9, 20),
    part('recovery', 2, 40),
  ]).flat(),
  part('cooldown', 2, 120),
];

/** 10 to 20 easy minutes, at the lifter's own easy pace where there is one. */
function easyFinish(coach: CardioCoach, usable: ReadonlySet<ModalityId>, minutes: number): Session {
  const { goal, prefs, history, now } = coach;
  const context = {
    ...{ now, available: usable, history: [] },
    prefs: { ...defaultPrefs(goal), skipped: prefs.skipped },
  };
  const modality =
    gentlest(usable) ?? (usable.has('walk') ? 'walk' : chooseModality('easy', context));
  const hard = modalityOf(modality).paceStyle === 'none' ? null : hardPace(modality, history, now);
  const steady = part('steady', 4, clamp(minutes, 10, 20) * 60);
  if (hard !== null) steady.cardio.pace = paceFor('easy', hard);
  return { modality, segments: [steady] };
}

/** HIIT for fat loss or fitness on fresh legs, easy zone 2 otherwise. */
function finisher(coach: CardioCoach, { freshnessOf }: ConditioningRequest, minutes: number) {
  const { goal, prefs, now } = coach;
  const usable = new Set([...placesFor(coach)].filter((id) => !isOuting(id)));
  const isLiftingFirst = goal === 'buildMuscle' || goal === 'getStronger';
  if (isLiftingFirst || Math.min(...LEGS.map(freshnessOf)) < TIRED_LEGS)
    return easyFinish(coach, usable, minutes);
  const modality = chooseModality('hiit', {
    ...{ now, available: usable, history: [] },
    prefs: { ...defaultPrefs(goal), skipped: prefs.skipped },
  });
  return { modality, segments: bursts(clamp(minutes, 8, 12)) };
}

/** Minutes of the lifter's own block after lifting; null when none is due. */
function ownMinutes(coach: CardioCoach, focus: Focus | null): number | null {
  const { prefs, minutesLeft, plannedMinutes } = coach;
  const isLegDay = focus !== null && loadOfFocus(focus).legHeavy;
  const capped = (minutes: number) => (isLegDay ? Math.min(minutes, LEG_DAY_MINUTES) : minutes);
  if (plannedMinutes !== null && (minutesLeft ?? 1) > 0) return capped(plannedMinutes);
  const left = minutesLeft ?? prefs.weeklyMinutes;
  if (!plansCardio(prefs) || !prefs.afterLifting.on || left <= 0) return null;
  return Math.min(capped(prefs.afterLifting.minutes), Math.max(MIN_AFTER_LIFTING, left));
}

const minutesOf = ({ segments }: Session): number =>
  Math.round(segments.reduce((sum, { seconds = 0 }) => sum + seconds, 0) / 60);

/** On a lighter day what comes after the lifting is easy and short, on the same machine. */
function eased(session: Session, easyMaxMinutes: number): Session {
  const minutes = Math.min(minutesOf(session), easyMaxMinutes);
  return { modality: session.modality, segments: afterLiftingSegments(minutes) };
}

function blockOf(
  asked: Session,
  usual: BlockPlacement,
  { easyMaxMinutes }: ConditioningRequest,
): ConditioningBlock {
  const isEased = easyMaxMinutes !== undefined && usual !== 'warmUp';
  const session = isEased ? eased(asked, easyMaxMinutes) : asked;
  const { exerciseId } = modalityOf(session.modality);
  return {
    ...{ placement: isEased ? 'zone2' : usual, modality: session.modality },
    minutes: minutesOf(session),
    slot: {
      ...{ id: CONDITIONING_SLOT, exercise: exerciseId, input: 'distance' },
      ...setsOfSegments(session.segments),
    },
  };
}

function ownBlock(coach: CardioCoach, request: ConditioningRequest): ConditioningBlock | null {
  const minutes = ownMinutes(coach, request.focus);
  if (minutes === null) return null;
  const modality = afterLiftingModality(coach.prefs, placesFor(coach));
  return blockOf({ modality, segments: afterLiftingSegments(minutes) }, 'zone2', request);
}

/** Minutes of a finisher asked for by hand, by the goal and the time. */
function finisherMinutes(goal: TrainingGoal, sessionMinutes: number): number {
  return goal === 'loseFat' && sessionMinutes >= 60 ? 15 : 10;
}

/** The cardio block of a session; null for none. */
export function planConditioning(
  coach: CardioCoach,
  request: ConditioningRequest,
): ConditioningBlock | null {
  const { choice, sessionMinutes } = request;
  if (choice === 'none' || sessionMinutes < MIN_SESSION) return null;
  if (choice === 'auto') return ownBlock(coach, request);
  if (choice === 'warmUp') return blockOf(warmUp(coach, sessionMinutes), choice, request);
  if (choice === 'finisher') {
    const minutes = finisherMinutes(coach.goal, sessionMinutes);
    return blockOf(finisher(coach, request, minutes), choice, request);
  }
  // Zone 2 is what the lifter's own block is: theirs when one is due, else the usual one.
  const easy = () => {
    const usable = new Set([...placesFor(coach)].filter((id) => !isOuting(id)));
    return easyFinish({ ...coach, goal: 'buildMuscle' }, usable, sessionMinutes >= 60 ? 20 : 15);
  };
  return ownBlock(coach, request) ?? blockOf(easy(), choice, request);
}
