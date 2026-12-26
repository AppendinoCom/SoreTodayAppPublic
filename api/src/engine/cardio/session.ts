import { isRunning, type ModalityId } from './modality.js';
import { paceFor, slowestPace, type PaceKind } from './paces.js';
import type { RunFocus } from './prefs.js';
import type { CardioSegment, SegmentKind } from './segment.js';
import { guidedSegments, type SessionType } from './template.js';

/**
 * A session laid out from a type, an activity and a length (the app's `buildSession`). A planned
 * item keeps only those, and is laid out from them on the day: without the lifter's paces every
 * part goes by effort, as when it is started from the plan (`planner_start.dart`).
 */

export interface SessionShape {
  /** The lifter's hard 5 km pace, seconds per kilometre; null goes by effort alone. */
  hard?: number | null;
  /** What running intervals are cut for. */
  focus?: RunFocus;
  /** The step of a beginner's run/walk, from 0. */
  runWalkStage?: number;
}

interface PartTarget {
  pace?: readonly [number, number] | undefined;
  meters?: number;
  incline?: number | undefined;
}

const part = (
  kind: SegmentKind,
  effort: number,
  seconds: number | null,
  { pace, meters, incline }: PartTarget = {},
): CardioSegment => ({
  ...(seconds !== null && { seconds }),
  ...(meters !== undefined && { meters }),
  cardio: {
    ...{ kind, effort },
    ...(pace !== undefined && { pace: [pace[0], pace[1]] }),
    ...(incline !== undefined && { incline }),
  },
});

const clamp = (value: number, min: number, max: number): number =>
  Math.min(max, Math.max(min, value));

const endsOf = (total: number) =>
  total >= 1800 ? { warmUp: 600, coolDown: 300 } : { warmUp: 300, coolDown: 180 };

function mainOf(total: number): number {
  const { warmUp, coolDown } = endsOf(total);
  return total - warmUp - coolDown;
}

function wrapped(total: number, main: readonly CardioSegment[]): CardioSegment[] {
  const { warmUp, coolDown } = endsOf(total);
  return [part('warmup', 3, warmUp), ...main, part('cooldown', 2, coolDown)];
}

const repeats = (count: number, work: CardioSegment, rest: CardioSegment): CardioSegment[] =>
  Array.from({ length: count }, (_, i) => (i < count - 1 ? [work, rest] : [work])).flat();

/** What a session is laid out from. */
interface Layout {
  total: number;
  modality: string;
  focus: RunFocus;
  /** The hard pace where one is known. */
  hard: number | null;
  paceOf(kind: PaceKind): PartTarget;
}

function steady({ total, paceOf }: Layout, kind: 'easy' | 'long'): CardioSegment[] {
  if (total <= 600) return [part('steady', 4, total)];
  return [part('warmup', 3, 300), part('steady', 4, total - 300, paceOf(kind))];
}

/** Repeats by distance between an easy warm-up and cool-down, as many as fit. */
function swimRepeats(
  { total, paceOf }: Layout,
  hard: number,
  work: { kind: 'tempo' | 'interval'; meters: number; rest: number; effort: number },
): CardioSegment[] {
  const { kind, meters, rest, effort } = work;
  const seconds = (slowestPace(kind, hard) * meters) / 1000;
  const count = clamp(Math.floor(mainOf(total) / (seconds + rest)), 3, 16);
  return wrapped(
    total,
    repeats(
      count,
      part('work', effort, null, { meters, ...paceOf(kind) }),
      part('recovery', 1, rest),
    ),
  );
}

function tempo(layout: Layout): CardioSegment[] {
  const { total, modality, hard, paceOf } = layout;
  if (modality === 'swim' && hard !== null)
    return swimRepeats(layout, hard, { kind: 'tempo', meters: 400, rest: 30, effort: 7 });
  const main = mainOf(total);
  if (main <= 1500) return wrapped(total, [part('work', 7, main, paceOf('tempo'))]);
  const block = Math.trunc((main - 120) / 2);
  const work = part('work', 7, block, paceOf('tempo'));
  return wrapped(total, repeats(2, work, part('recovery', 3, 120)));
}

function intervals(layout: Layout): CardioSegment[] {
  const { total, modality, focus, hard, paceOf } = layout;
  if (modality === 'swim' && hard !== null)
    return swimRepeats(layout, hard, { kind: 'interval', meters: 100, rest: 20, effort: 8 });
  const main = mainOf(total);
  if (isRunning(modality as ModalityId) && hard !== null && focus !== 'beginner') {
    const isLong = focus === 'tenK';
    const [meters, rest] = isLong ? [1000, 120] : [400, 90];
    const count = clamp(
      Math.floor(main / ((slowestPace('interval', hard) * meters) / 1000 + rest)),
      3,
      isLong ? 6 : 10,
    );
    const work = part('work', 8, null, { meters, ...paceOf('interval') });
    return wrapped(total, repeats(count, work, part('recovery', 2, rest)));
  }
  const count = clamp(Math.floor(main / 120), 4, 10);
  return wrapped(total, repeats(count, part('work', 8, 60), part('recovery', 3, 60)));
}

function hills({ total, modality }: Layout): CardioSegment[] {
  const onTreadmill = modality === 'treadmill' || modality === 'walk';
  const rest = onTreadmill ? 120 : 90;
  const count = clamp(Math.floor(mainOf(total) / (60 + rest)), 4, 8);
  return wrapped(
    total,
    repeats(
      count,
      part('work', 8, 60, { incline: onTreadmill ? 6 : undefined }),
      part('recovery', 3, rest, { incline: onTreadmill ? 1 : undefined }),
    ),
  );
}

function hiit({ total }: Layout): CardioSegment[] {
  const count = clamp(Math.floor(mainOf(total) / 60), 6, 12);
  return wrapped(total, repeats(count, part('work', 9, 20), part('recovery', 2, 40)));
}

/** From eight one-minute runs to half an hour without a break: seconds run and walked, rounds. */
const RUN_WALK_STEPS: readonly (readonly [run: number, walk: number, rounds: number])[] = [
  [60, 120, 8],
  [90, 120, 7],
  [120, 120, 6],
  [180, 90, 6],
  [300, 90, 4],
  [480, 60, 3],
  [720, 60, 2],
  [900, 60, 2],
  [1800, 0, 1],
];
export const LAST_RUN_WALK_STAGE = RUN_WALK_STEPS.length - 1;

function runWalk(stage: number): CardioSegment[] {
  const [run, walk, rounds] = RUN_WALK_STEPS[
    clamp(stage, 0, LAST_RUN_WALK_STAGE)
  ] as (typeof RUN_WALK_STEPS)[number];
  return [
    part('warmup', 3, 300),
    ...repeats(rounds, part('work', 5, run), part('recovery', 3, walk)),
    part('cooldown', 2, 300),
  ];
}

/** A session of a type and an activity of about `minutes`. */
export function plannedSegments(
  type: SessionType,
  modality: string,
  minutes: number,
  { hard = null, focus = 'keepFit', runWalkStage = 0 }: SessionShape = {},
): CardioSegment[] {
  const layout: Layout = {
    ...{ total: clamp(minutes, 5, 240) * 60, modality, focus, hard },
    paceOf: (kind) => (hard === null ? {} : { pace: paceFor(kind, hard) }),
  };
  switch (type) {
    case 'easy':
    case 'long':
      return steady(layout, type);
    case 'recoveryWalk':
      return [part('steady', 2, layout.total)];
    case 'tempo':
      return tempo(layout);
    case 'intervals':
      return intervals(layout);
    case 'hills':
      return hills(layout);
    case 'hiit':
      return hiit(layout);
    case 'runWalk':
      return runWalk(runWalkStage);
  }
}

/** A block after lifting: easy zone 2 without a warm-up. */
export const afterLiftingSegments = (minutes: number): CardioSegment[] =>
  guidedSegments('fatBurn', minutes, true);
