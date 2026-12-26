import { blocksOfSegments, segmentsOfBlocks, type CardioBlock } from './block.js';
import {
  sameJson,
  targetOf,
  zoneTarget,
  type CardioSegment,
  type CardioTarget,
} from './segment.js';
import { plannedSetsOf, type PlannedSet } from '../plan/planned-sets.js';

/**
 * A cardio session as the sets of a slot and back (the app's `cardio_plan.dart`): one planned set
 * per part, in order, each with its time or distance and its target. The warm-up is a warm-up
 * set, every other part a working set.
 */

export interface StoredCardioSet {
  /** A run of identical sets is written once with how many there are. */
  x?: number;
  seconds?: number;
  meters?: number;
  cardio: CardioTarget;
}

/** The groups of a slot document a session fills; an empty one is left out, as the app writes it. */
export interface CardioSlotSets {
  warmups?: StoredCardioSet[];
  sets?: StoredCardioSet[];
}

const isWarmup = (segment: CardioSegment): boolean => segment.cardio.kind === 'warmup';

const storedSet = (segment: CardioSegment): StoredCardioSet => ({
  ...(segment.seconds === undefined ? {} : { seconds: segment.seconds }),
  ...(segment.meters === undefined ? {} : { meters: segment.meters }),
  cardio: segment.cardio,
});

/** The parts as a slot runs them: the warm-ups first, each in its order. */
const warmupsFirst = (segments: readonly CardioSegment[]): CardioSegment[] => [
  ...segments.filter(isWarmup),
  ...segments.filter((segment) => !isWarmup(segment)),
];

/** The parts one by one as the plan keeps a built session (`cardio.segments`). */
export const plannedSegmentsOf = (segments: readonly CardioSegment[]): StoredCardioSet[] =>
  warmupsFirst(segments).map(storedSet);

function encodeRuns(segments: readonly CardioSegment[]): StoredCardioSet[] {
  const runs: { set: StoredCardioSet; count: number }[] = [];
  for (const segment of segments) {
    const set = storedSet(segment);
    const last = runs.at(-1);
    if (last !== undefined && sameJson(last.set, set)) last.count += 1;
    else runs.push({ set, count: 1 });
  }
  return runs.map(({ set, count }) => (count > 1 ? { x: count, ...set } : set));
}

export function setsOfSegments(segments: readonly CardioSegment[]): CardioSlotSets {
  const warmups = encodeRuns(segments.filter(isWarmup));
  const sets = encodeRuns(segments.filter((segment) => !isWarmup(segment)));
  return {
    ...(warmups.length > 0 ? { warmups } : {}),
    ...(sets.length > 0 ? { sets } : {}),
  };
}

export const setsOfBlocks = (blocks: readonly CardioBlock[]): CardioSlotSets =>
  setsOfSegments(segmentsOfBlocks(blocks));

function amountOf(set: PlannedSet): { seconds?: number; meters?: number } {
  const { seconds, meters } = set;
  return {
    ...(typeof seconds === 'number' ? { seconds: Math.round(seconds) } : {}),
    ...(typeof meters === 'number' ? { meters } : {}),
  };
}

function storedTarget(set: PlannedSet): CardioTarget | null {
  const cardio = set['cardio'];
  return typeof cardio === 'object' && cardio !== null
    ? targetOf(cardio as Record<string, unknown>)
    : null;
}

/** The parts of sets that make up a structured session: two or more, each with a target. */
export function segmentsOfSets(sets: readonly PlannedSet[]): CardioSegment[] | null {
  if (sets.length < 2) return null;
  const segments: CardioSegment[] = [];
  for (const set of sets) {
    const cardio = storedTarget(set);
    if (cardio === null) return null;
    segments.push({ ...amountOf(set), cardio });
  }
  return segments;
}

/**
 * The blocks a slot's sets make: a structured session as it was built; plain sets of time or
 * distance each a part at zone 2, so an older plan opens too. A set with neither gets ten minutes.
 */
export function blocksOfSlot(slot: Record<string, unknown>): CardioBlock[] {
  const sets = plannedSetsOf(slot);
  const segments = segmentsOfSets(sets);
  if (segments !== null) return blocksOfSegments(segments);
  return sets.map((set) => {
    const amount = amountOf(set);
    const isEmpty = amount.seconds === undefined && amount.meters === undefined;
    const kind = set.type === 'warmup' ? 'warmup' : 'steady';
    return {
      type: 'step',
      part: {
        ...(isEmpty ? { seconds: 600 } : amount),
        cardio: storedTarget(set) ?? zoneTarget(kind, 2, 2),
      },
    };
  });
}

/** A plan that is just this session: a routine of the lifter's or a finished workout's own plan. */
export function cardioRoutine(input: {
  id: string;
  name: string;
  exerciseId: string;
  segments: readonly CardioSegment[];
}): Record<string, unknown> {
  return {
    id: input.id,
    name: input.name,
    slots: [
      {
        id: `${input.id}-cardio`,
        exercise: input.exerciseId,
        ...setsOfSegments(input.segments),
        input: 'distance',
      },
    ],
  };
}
