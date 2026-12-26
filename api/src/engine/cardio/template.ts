import { blocksOfSegments, type CardioBlock } from './block.js';
import {
  zoneOfEffort,
  zoneTarget,
  type CardioSegment,
  type GuidedIntent,
  type SegmentKind,
} from './segment.js';

/**
 * What a built session starts from (the app's `cardio_template.dart` and `guided_session.dart`).
 * A template only fills in blocks; every block stays editable.
 */
export const TEMPLATES = [
  'easy',
  'fatBurn',
  'tempo',
  'intervals',
  'hiit',
  'runWalk',
  'custom',
] as const;
export type CardioTemplate = (typeof TEMPLATES)[number];

export const SESSION_TYPES = [
  'easy',
  'long',
  'tempo',
  'intervals',
  'hills',
  'hiit',
  'recoveryWalk',
  'runWalk',
] as const;
export type SessionType = (typeof SESSION_TYPES)[number];

export const isHardType = (type: SessionType): boolean =>
  type === 'tempo' || type === 'intervals' || type === 'hills' || type === 'hiit';

/** The minutes a template is laid out over when nothing else says. */
export const TEMPLATE_MINUTES = 30;
const GUIDED_MIN = 5;
const GUIDED_MAX = 120;
/** Intervals need room for repeats: only above this many minutes. */
const INTERVALS_ABOVE = 10;
/** Time left over below this goes to the warm-up; from it on it is an easy part before the work. */
const LEAD_MINUTES = 3;

const INTENT_OF: Partial<Record<CardioTemplate, GuidedIntent>> = {
  easy: 'endurance',
  fatBurn: 'fatBurn',
  tempo: 'tempo',
  intervals: 'intervals',
};
/** The minutes a template is laid out over; null for one with a length of its own. */
export const templateMinutes = (template: CardioTemplate): number | null =>
  INTENT_OF[template] === undefined ? null : TEMPLATE_MINUTES;

const TEMPLATE_OF: Record<GuidedIntent, CardioTemplate> = {
  endurance: 'easy',
  fatBurn: 'fatBurn',
  tempo: 'tempo',
  intervals: 'intervals',
};

/** A part in minutes and zones, before it becomes a segment. */
type Part = readonly [kind: SegmentKind, minutes: number, zoneFrom: number, zoneTo: number];

/** Warm-up and cool-down of a guided session, in minutes. */
function guidedEnds(minutes: number): { warmUp: number; coolDown: number } {
  if (minutes <= 10) return { warmUp: 2, coolDown: 1 };
  if (minutes <= 20) return { warmUp: 3, coolDown: 2 };
  if (minutes <= 40) return { warmUp: 5, coolDown: 3 };
  return minutes <= 60 ? { warmUp: 8, coolDown: 4 } : { warmUp: 10, coolDown: 5 };
}

const repeats = <T>(count: number, work: T, rest: T): T[] =>
  Array.from({ length: count }, (_, i) => (i < count - 1 ? [work, rest] : [work])).flat();

const clamp = (value: number, min: number, max: number): number =>
  Math.min(max, Math.max(min, value));

function tempoCore(main: number): Part[] {
  if (main <= 20) return [['work', main, 3, 4]];
  const count = clamp(Math.trunc((main + 2) / 12), 1, 4);
  return repeats<Part>(count, ['work', 10, 3, 4], ['recovery', 2, 1, 2]);
}

function intervalsCore(main: number): Part[] {
  const [work, rest, most] = main <= 15 ? [1, 1, 8] : main <= 30 ? [2, 2, 8] : [4, 3, 6];
  const count = clamp(Math.trunc((main + rest) / (work + rest)), 1, most);
  return repeats<Part>(count, ['work', work, 4, 5], ['recovery', rest, 1, 2]);
}

function coreOf(intent: GuidedIntent, main: number): Part[] {
  switch (intent) {
    case 'fatBurn':
      return [['steady', main, 2, 2]];
    case 'endurance':
      return [['steady', main, 2, 3]];
    case 'tempo':
      return tempoCore(main);
    case 'intervals':
      return intervalsCore(main);
  }
}

/**
 * A guided session of exactly `minutes` (5 to 120): a warm-up, the main part and a cool-down in
 * whole minutes. A block after lifting has no warm-up: the lifting was one.
 */
export function guidedSegments(
  intent: GuidedIntent,
  minutes: number,
  afterLifting = false,
): CardioSegment[] {
  const total = clamp(minutes, GUIDED_MIN, GUIDED_MAX);
  const ends = guidedEnds(total);
  const warmUp = afterLifting ? 0 : ends.warmUp;
  const main = total - warmUp - ends.coolDown;
  const core = coreOf(intent, main);
  const left = main - core.reduce((sum, part) => sum + part[1], 0);
  const lead = left >= LEAD_MINUTES || afterLifting ? left : 0;
  const opening = warmUp + left - lead;
  const parts: Part[] = [
    ...(opening > 0 ? [['warmup', opening, 1, 2] as const] : []),
    ...(lead > 0 ? [['steady', lead, 2, 2] as const] : []),
    ...core,
    ['cooldown', ends.coolDown, 1, 2],
  ];
  return parts.map(([kind, length, from, to]) => ({
    seconds: length * 60,
    cardio: zoneTarget(kind, from, to, intent),
  }));
}

const timed = (kind: SegmentKind, seconds: number, from: number, to: number): CardioSegment => ({
  seconds,
  cardio: zoneTarget(kind, from, to),
});
const step = (kind: SegmentKind, seconds: number, from: number, to: number): CardioBlock => ({
  type: 'step',
  part: timed(kind, seconds, from, to),
});

export const NEW_BLOCKS = ['warmup', 'steady', 'intervals', 'cooldown'] as const;
export type NewBlock = (typeof NEW_BLOCKS)[number];

/** A new block as *Add block* gives it. */
export function newBlock(kind: NewBlock): CardioBlock {
  if (kind === 'steady') return step('steady', 600, 2, 2);
  if (kind !== 'intervals') return step(kind, 300, 1, 2);
  return {
    type: 'intervals',
    work: timed('work', 30, 4, 5),
    rest: timed('recovery', 30, 1, 2),
    rounds: 8,
    restAfterLast: false,
  };
}

/** The blocks a template fills in for about `minutes`. */
export function templateBlocks(
  template: CardioTemplate,
  minutes: number = TEMPLATE_MINUTES,
): CardioBlock[] {
  const intent = INTENT_OF[template];
  if (intent !== undefined) {
    const least = intent === 'intervals' ? INTERVALS_ABOVE + 1 : GUIDED_MIN;
    return blocksOfSegments(guidedSegments(intent, clamp(minutes, least, GUIDED_MAX)));
  }
  if (template === 'hiit') {
    return [
      newBlock('warmup'),
      {
        type: 'intervals',
        work: timed('work', 20, 5, 5),
        rest: timed('recovery', 40, 1, 2),
        rounds: 10,
        restAfterLast: false,
      },
      step('cooldown', 180, 1, 2),
    ];
  }
  if (template === 'runWalk') {
    return [
      step('warmup', 300, 1, 1),
      {
        type: 'intervals',
        work: timed('work', 60, 2, 3),
        rest: timed('recovery', 90, 1, 1),
        rounds: 8,
        restAfterLast: false,
      },
      step('cooldown', 300, 1, 1),
    ];
  }
  return [newBlock('warmup'), step('steady', 1200, 2, 2), newBlock('cooldown')];
}

/** The template blocks read as: the guided intent their parts carry, else custom. */
export function templateOfSegments(segments: readonly CardioSegment[]): CardioTemplate {
  const guide = segments.find((segment) => segment.cardio.guide !== undefined)?.cardio.guide;
  return guide === undefined ? 'custom' : (TEMPLATE_OF[guide] ?? 'custom');
}

/** The kind of session the blocks count as: the template's, a custom one by its hardest block. */
export function builtSessionType(
  template: CardioTemplate,
  blocks: readonly CardioBlock[],
): SessionType {
  if (template === 'easy' || template === 'fatBurn') return 'easy';
  if (template !== 'custom') return template;
  if (blocks.some((block) => block.type === 'intervals')) return 'intervals';
  const hard = blocks.some(
    (block) => block.type === 'step' && zoneOfEffort(block.part.cardio.effort) >= 3,
  );
  return hard ? 'tempo' : 'easy';
}
