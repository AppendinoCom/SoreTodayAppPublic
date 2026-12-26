import {
  segmentSeconds,
  targetOf,
  zoneOfEffort,
  type CardioSegment,
  type CardioTarget,
} from '../cardio/segment.js';
import { segmentsOfSets } from '../cardio/slot.js';
import { isRecord } from '../plan/program-day.js';
import type { PlannedSet } from '../plan/planned-sets.js';

/**
 * Planned cardio on a lighter day (the app's `eased_cardio.dart`,
 * docs/wellness/READINESS_PLAN.md 11.5): the main part one steady one in zone 2, about a quarter
 * shorter; the warm-up and the cool-down stay.
 */

const EFFORT_CAP = 5;
const KEPT_SHARE = 0.75;
const SHORTEST_SECONDS = 15 * 60;

const kindOf = (segment: CardioSegment) => segment.cardio.kind;
const secondsOf = (segments: readonly CardioSegment[]): number =>
  segments.reduce((sum, segment) => sum + segmentSeconds(segment), 0);

/** The main part's seconds: its share in whole minutes, never under what a session needs. */
export function easedMainSeconds(main: number, ends: number): number {
  const share = Math.round((main * KEPT_SHARE) / 60) * 60;
  return Math.min(main, Math.max(share, SHORTEST_SECONDS - ends));
}

/** A run/walk step: work, all of it easy. */
function isRunWalk(segments: readonly CardioSegment[]): boolean {
  const work = segments.filter((segment) => kindOf(segment) === 'work');
  return work.length > 0 && work.every(({ cardio }) => cardio.effort <= EFFORT_CAP);
}

/** What the lifter picked for themself stays: a guided session, a free one with a goal, a walk. */
const isLeftAlone = (segments: readonly CardioSegment[]): boolean =>
  isRunWalk(segments) ||
  segments.every(({ cardio }) => zoneOfEffort(cardio.effort) <= 1) ||
  segments.some(({ cardio }) => cardio['goal'] !== undefined) ||
  (segments.some(({ cardio }) => cardio.guide !== undefined) && kindOf(segments[0]!) === 'warmup');

/** The main part between the warm-ups in front and the cool-downs behind. */
function split(segments: readonly CardioSegment[]) {
  let start = 0;
  let end = segments.length;
  while (start < end && kindOf(segments[start]!) === 'warmup') start += 1;
  while (end > start && kindOf(segments[end - 1]!) === 'cooldown') end -= 1;
  return {
    before: segments.slice(0, start),
    main: segments.slice(start, end),
    after: segments.slice(end),
  };
}

const guided = (segment: CardioSegment, guide: CardioTarget['guide']): CardioSegment =>
  segment.cardio.guide === undefined || guide === undefined
    ? segment
    : { ...segment, cardio: { ...segment.cardio, guide } };

/** The one steady part; a pace, grade or zones of a harder effort do not fit it any more. */
function steadyPart(first: CardioTarget, seconds: number, effort: number, isEasy: boolean) {
  const { pace, incline, zoneTo, guide } = first;
  const kept = {
    ...(pace !== undefined && { pace }),
    ...(incline !== undefined && { incline }),
    ...(zoneTo !== undefined && { zoneTo }),
  };
  const aim = isEasy || guide === undefined ? guide : 'fatBurn';
  const cardio: CardioTarget = {
    kind: 'steady',
    effort,
    ...(isEasy && kept),
    ...(aim !== undefined && { guide: aim }),
  };
  return { seconds, cardio } satisfies CardioSegment;
}

/** The session made easier; null when it stays as planned. */
export function easedCardio(segments: readonly CardioSegment[]): CardioSegment[] | null {
  if (segments.length === 0 || isLeftAlone(segments)) return null;
  const { before, main, after } = split(segments);
  const [first] = main;
  if (first === undefined) return null;
  const planned = secondsOf(main);
  const seconds = easedMainSeconds(planned, secondsOf(before) + secondsOf(after));
  const effort = Math.min(EFFORT_CAP, Math.max(...main.map(({ cardio }) => cardio.effort)));
  const isEasy = main.every(({ cardio }) => cardio.kind === 'steady' && cardio.effort === effort);
  if (isEasy && seconds === planned) return null;
  const part = steadyPart(first.cardio, seconds, effort, isEasy);
  const { guide } = part.cardio;
  return [
    ...before.map((segment) => guided(segment, guide)),
    part,
    ...after.map((segment) => guided(segment, guide)),
  ];
}

const numberOf = (value: unknown): number | undefined =>
  typeof value === 'number' ? value : undefined;

/** A single set with a target reads as a session of one part. */
function singleSegment(sets: readonly PlannedSet[]): CardioSegment[] | null {
  const [set] = sets;
  if (sets.length !== 1 || set === undefined || !isRecord(set['cardio'])) return null;
  const seconds = numberOf(set['seconds']);
  const meters = numberOf(set['meters']);
  return [
    {
      ...(seconds !== undefined && { seconds }),
      ...(meters !== undefined && { meters }),
      cardio: targetOf(set['cardio']),
    },
  ];
}

const isWarmup = (set: PlannedSet): boolean => set.type === 'warmup';

/** Sets without targets get shorter only, each in proportion: how hard they are is not known. */
function shortened(sets: readonly PlannedSet[]): PlannedSet[] | null {
  if (sets.some((set) => isRecord(set['cardio']))) return null;
  const timeOf = (part: readonly PlannedSet[]): number =>
    part.reduce((sum, set) => sum + (numberOf(set['seconds']) ?? 0), 0);
  const main = timeOf(sets.filter((set) => !isWarmup(set)));
  if (main <= 0) return null;
  const eased = easedMainSeconds(main, timeOf(sets.filter(isWarmup)));
  if (eased === main) return null;
  return sets.map((set) => {
    const seconds = numberOf(set['seconds']);
    const meters = numberOf(set['meters']);
    if (isWarmup(set) || seconds === undefined) return set;
    return {
      ...set,
      seconds: Math.round((seconds * eased) / main),
      ...(meters !== undefined && { meters: Math.round((meters * eased) / main / 10) * 10 }),
    };
  });
}

/** The planned sets of a cardio slot on a lighter day; null when they stay as planned. */
export function easedCardioSets(sets: readonly PlannedSet[]): PlannedSet[] | null {
  const segments = segmentsOfSets(sets) ?? singleSegment(sets);
  if (segments === null) return shortened(sets);
  const eased = easedCardio(segments);
  return (
    eased?.map(({ seconds, meters, cardio }) => ({
      type: cardio.kind === 'warmup' ? 'warmup' : 'working',
      ...(seconds !== undefined && { seconds }),
      ...(meters !== undefined && { meters }),
      cardio,
    })) ?? null
  );
}
