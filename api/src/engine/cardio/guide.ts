import { blocksOfSegments, segmentsOfBlocks } from './block.js';
import {
  segmentSeconds,
  targetOf,
  zoneSpanOf,
  type CardioSegment,
  type SegmentKind,
} from './segment.js';

/**
 * A planned cardio session as it is led while it is done, part after part (the app's
 * `runsByTimer`, `live_phase.dart` and `roundOf`, `blockOf` of `cardio_block.dart`).
 */

export interface GuidePart {
  kind: SegmentKind;
  /** Null for a part that ends on distance or by hand. */
  seconds: number | null;
  meters: number | null;
  /** How long it will take: its time, or its distance at its pace. */
  estimated_seconds: number;
  effort: number;
  zone_from: number;
  zone_to: number;
  /** Seconds per kilometre, the faster end first. */
  pace: [number, number] | null;
  incline: number | null;
  /** The round of an interval set, from 1; null outside one. */
  round: { at: number; of: number } | null;
  /** The block of the session, from 1. */
  block: { at: number; of: number };
}

/** What a session of one open part runs towards. */
export interface SessionGoal {
  kind: 'none' | 'time' | 'distance';
  /** Seconds or metres; null without a goal. */
  value: number | null;
}

export interface SessionGuide {
  parts: GuidePart[];
  /** Its hard parts are easy enough to be a run between walks. */
  run_walk: boolean;
  /** Set on a session started freely: one part that only the lifter ends. */
  goal: SessionGoal | null;
}

type Stored = Readonly<Record<string, unknown>>;

const isRecord = (value: unknown): value is Stored => typeof value === 'object' && value !== null;
const amount = (value: unknown): number | null =>
  typeof value === 'number' && value > 0 ? value : null;

function segmentOf(set: Stored): CardioSegment | null {
  if (!isRecord(set['cardio'])) return null;
  const [seconds, meters] = [amount(set['seconds']), amount(set['meters'])];
  return {
    ...(seconds !== null && { seconds: Math.round(seconds) }),
    ...(meters !== null && { meters }),
    cardio: targetOf(set['cardio']),
  };
}

/** A stored goal; one of a time or a distance that is not above zero reads as none. */
function goalOf(stored: unknown): SessionGoal | null {
  if (!isRecord(stored)) return null;
  const value = amount(stored['value']);
  const { kind } = stored;
  if (value === null || (kind !== 'time' && kind !== 'distance'))
    return { kind: 'none', value: null };
  return { kind, value: kind === 'time' ? Math.round(value) : value };
}

/** Every hard part is an easy run (the app's `isRunWalkPlan`). */
function isRunWalk(segments: readonly CardioSegment[]): boolean {
  const work = segments.filter(({ cardio }) => cardio.kind === 'work');
  return work.length > 0 && work.every(({ cardio }) => cardio.effort <= 5);
}

type Place = Pick<GuidePart, 'round' | 'block'>;

/** Where each part stands: its block, and in an interval set its round, a rest with its work. */
function placesOf(segments: readonly CardioSegment[]): Place[] {
  const blocks = blocksOfSegments(segments);
  return blocks.flatMap((block, index) =>
    segmentsOfBlocks([block]).map((_, at) => ({
      block: { at: index + 1, of: blocks.length },
      round: block.type === 'intervals' ? { at: Math.floor(at / 2) + 1, of: block.rounds } : null,
    })),
  );
}

function partOf(segment: CardioSegment, place: Place | undefined): GuidePart {
  const { cardio, seconds = null, meters = null } = segment;
  const { from, to } = zoneSpanOf(cardio);
  const { kind, effort, pace = null, incline = null } = cardio;
  return {
    ...{ kind, seconds, meters, effort, pace, incline },
    ...{ estimated_seconds: segmentSeconds(segment), zone_from: from, zone_to: to },
    ...(place ?? { round: null, block: { at: 1, of: 1 } }),
  };
}

/** Every part of a session as it is led. */
export function guideParts(segments: readonly CardioSegment[]): GuidePart[] {
  const places = placesOf(segments);
  return segments.map((segment, at) => partOf(segment, places[at]));
}

/**
 * How the planned sets of an exercise are led, warm-up first; null for sets that are no session:
 * then each is filled in by hand. A session has at least two parts, or one with a goal.
 */
export function guideOf(planned: readonly (Stored | null)[]): SessionGuide | null {
  const segments = planned.map((set) => (set === null ? null : segmentOf(set)));
  if (segments.length === 0 || !segments.every((segment) => segment !== null)) return null;
  const [first] = segments as [CardioSegment];
  const goal = segments.length === 1 ? goalOf(first.cardio['goal']) : null;
  if (segments.length === 1 && goal === null) return null;
  // Open: only the lifter ends it, not even its goal does.
  const run = goal === null ? segments : [{ cardio: first.cardio }];
  return {
    ...{ parts: guideParts(run), run_walk: isRunWalk(run), goal },
  };
}
