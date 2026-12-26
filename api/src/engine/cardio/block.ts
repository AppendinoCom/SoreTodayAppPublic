import { sameSegment, segmentSeconds, type CardioSegment, type CardioTarget } from './segment.js';

/**
 * A cardio session as the lifter builds it (the app's `cardio_block.dart`): single parts and
 * interval sets. It is stored as the flat segments the blocks make, the parts of an interval set
 * marked with the set's number (`cardio.block`), so it reads back as the same blocks.
 */

export const MIN_ROUNDS = 2;
export const MAX_ROUNDS = 50;

export interface StepBlock {
  type: 'step';
  part: CardioSegment;
}

/** `rounds` of `work`, each followed by `rest`; the last one only with `restAfterLast`. */
export interface IntervalBlock {
  type: 'intervals';
  work: CardioSegment;
  rest: CardioSegment;
  rounds: number;
  restAfterLast: boolean;
}

export type CardioBlock = StepBlock | IntervalBlock;

const withTarget = (part: CardioSegment, change: Partial<CardioTarget>): CardioSegment => ({
  ...part,
  cardio: { ...part.cardio, ...change },
});

function withoutBlock(part: CardioSegment): CardioSegment {
  const cardio = { ...part.cardio };
  delete cardio.block;
  return { ...part, cardio };
}

function segmentsOf(block: CardioBlock, number: number): CardioSegment[] {
  if (block.type === 'step') return [withoutBlock(block.part)];
  const work = withTarget(block.work, { kind: 'work', block: number });
  const rest = withTarget(block.rest, { kind: 'recovery', block: number });
  const rests = block.restAfterLast ? block.rounds : block.rounds - 1;
  return Array.from({ length: block.rounds }, (_, i) => (i < rests ? [work, rest] : [work])).flat();
}

/** The flat segments the blocks run as, in order; interval sets numbered from 1. */
export function segmentsOfBlocks(blocks: readonly CardioBlock[]): CardioSegment[] {
  let number = 0;
  return blocks.flatMap((block) => segmentsOf(block, block.type === 'intervals' ? ++number : 0));
}

export const secondsOfBlock = (block: CardioBlock): number =>
  segmentsOf(block, 1).reduce((sum, segment) => sum + segmentSeconds(segment), 0);

/** Its planned distance, where every part has one; null otherwise. */
export function metersOfSegments(segments: readonly CardioSegment[]): number | null {
  if (segments.length === 0 || segments.some((s) => s.meters === undefined)) return null;
  return segments.reduce((sum, segment) => sum + (segment.meters ?? 0), 0);
}

/**
 * Segments read back as blocks: parts marked with one interval set's number are that set; a
 * session stored before there were blocks has its repeats of a hard part and its recovery read as
 * interval sets; everything else is a single part each.
 */
export function blocksOfSegments(segments: readonly CardioSegment[]): CardioBlock[] {
  return segments.some((segment) => segment.cardio.block !== undefined)
    ? markedBlocks(segments)
    : repeatedBlocks(segments);
}

function markedBlocks(segments: readonly CardioSegment[]): CardioBlock[] {
  const blocks: CardioBlock[] = [];
  let i = 0;
  while (i < segments.length) {
    const first = segments[i] as CardioSegment;
    const number = first.cardio.block;
    if (number === undefined) {
      blocks.push({ type: 'step', part: first });
      i += 1;
      continue;
    }
    let end = i;
    while (end < segments.length && segments[end]?.cardio.block === number) end += 1;
    blocks.push(intervalOf(segments.slice(i, end)));
    i = end;
  }
  return blocks;
}

/** One marked set: its first work and rest part, a round per work part; without a rest, its work's length. */
function intervalOf(parts: readonly CardioSegment[]): IntervalBlock {
  const works = parts.filter((part) => part.cardio.kind !== 'recovery');
  const work = works[0] ?? (parts[0] as CardioSegment);
  const rest = parts.find((part) => part.cardio.kind === 'recovery') ?? {
    seconds: work.seconds ?? 60,
    cardio: { ...work.cardio, kind: 'recovery' as const },
  };
  return {
    type: 'intervals',
    work: withoutBlock(work),
    rest: withoutBlock(rest),
    rounds: Math.min(MAX_ROUNDS, Math.max(1, works.length)),
    restAfterLast: parts.at(-1)?.cardio.kind === 'recovery',
  };
}

function repeatedBlocks(segments: readonly CardioSegment[]): CardioBlock[] {
  const blocks: CardioBlock[] = [];
  let i = 0;
  while (i < segments.length) {
    const work = segments[i] as CardioSegment;
    const rest = segments[i + 1];
    const rounds = rest === undefined ? 1 : roundsAt(segments, i, work, rest);
    if (rest === undefined || rounds < 2) {
      blocks.push({ type: 'step', part: work });
      i += 1;
      continue;
    }
    const last = segments[i + rounds * 2 - 1];
    const restAfterLast = last !== undefined && sameSegment(last, rest);
    blocks.push({ type: 'intervals', work, rest, rounds, restAfterLast });
    i += rounds * 2 - (restAfterLast ? 0 : 1);
  }
  return blocks;
}

/** How many times `work` comes back unchanged with `rest` between, from `start`. */
function roundsAt(
  segments: readonly CardioSegment[],
  start: number,
  work: CardioSegment,
  rest: CardioSegment,
): number {
  if (work.cardio.kind !== 'work' || rest.cardio.kind !== 'recovery') return 1;
  let rounds = 1;
  let at = start + 2;
  while (at < segments.length && sameSegment(segments[at] as CardioSegment, work)) {
    const between = segments[at - 1];
    if (between === undefined || !sameSegment(between, rest)) break;
    rounds += 1;
    at += 2;
  }
  return rounds;
}

const isWarmup = (block: CardioBlock): boolean =>
  block.type === 'step' && block.part.cardio.kind === 'warmup';
const isCooldown = (block: CardioBlock): boolean =>
  block.type === 'step' && block.part.cardio.kind === 'cooldown';

/** Warm-ups first and cool-downs last, the rest in their order. */
export function withEndsInPlace(blocks: readonly CardioBlock[]): CardioBlock[] {
  return [
    ...blocks.filter(isWarmup),
    ...blocks.filter((block) => !isWarmup(block) && !isCooldown(block)),
    ...blocks.filter(isCooldown),
  ];
}

/** The blocks with one added: a warm-up at the start, anything else before the cool-down. */
export function withBlockAdded(blocks: readonly CardioBlock[], block: CardioBlock): CardioBlock[] {
  if (isWarmup(block)) return [block, ...blocks];
  const at = blocks.findIndex(isCooldown);
  if (isCooldown(block) || at < 0) return [...blocks, block];
  return [...blocks.slice(0, at), block, ...blocks.slice(at)];
}

/** The blocks with the one at `from` moved to `to` (once taken out), the ends kept in place. */
export function withBlockMoved(
  blocks: readonly CardioBlock[],
  from: number,
  to: number,
): CardioBlock[] {
  const moved = [...blocks];
  const [block] = moved.splice(from, 1);
  if (block === undefined) return moved;
  moved.splice(Math.min(moved.length, Math.max(0, to)), 0, block);
  return withEndsInPlace(moved);
}

/** At least one block, and every part has a time or a distance. */
export function canRunBlocks(blocks: readonly CardioBlock[]): boolean {
  return (
    blocks.length > 0 &&
    segmentsOfBlocks(blocks).every((s) => (s.seconds ?? 0) > 0 || (s.meters ?? 0) > 0)
  );
}
