import type {
  CardioBlock,
  CardioPart,
  CardioRequest,
  CardioSession,
  IntervalBlock,
  StepBlock,
  ZonePick,
} from './types';

/** Changes to the blocks of a session. What they add up to comes back from the API. */

/** The time an endless or unset steady part gets when it is set by time, as in the app. */
const USUAL_SECONDS = 600;

export const patchBlock = (
  blocks: readonly CardioBlock[],
  index: number,
  block: CardioBlock,
): CardioBlock[] => blocks.map((old, i) => (i === index ? block : old));

export const withoutBlock = (blocks: readonly CardioBlock[], index: number): CardioBlock[] =>
  blocks.filter((_, i) => i !== index);

export const withPart = (block: StepBlock, part: CardioPart): StepBlock => ({ ...block, part });

export const isByDistance = (part: CardioPart): boolean =>
  part.seconds === undefined && part.meters !== undefined;

/** A part set by time or by distance, never both. */
export function measuredBy(part: CardioPart, by: 'time' | 'distance', metres: number): CardioPart {
  const { seconds, meters, cardio } = part;
  return by === 'distance'
    ? { meters: meters ?? metres, cardio }
    : { seconds: seconds ?? USUAL_SECONDS, cardio };
}

/** A part aiming at another zone; what else its target says stays. */
export const withZone = (part: CardioPart, zone: ZonePick): CardioPart => ({
  ...part,
  cardio: { ...part.cardio, effort: zone.effort, zoneTo: zone.to },
});

/** The zones a part aims at: as just picked here, else as the API read its target. */
export function zoneOf(
  part: CardioPart,
  zones: readonly ZonePick[],
  read: { zone_from: number; zone_to: number } | undefined,
): { from: number; to: number } {
  const picked = zones.find(
    (zone) => zone.effort === part.cardio.effort && zone.to === part.cardio.zoneTo,
  );
  if (picked) return picked;
  return read ? { from: read.zone_from, to: read.zone_to } : { from: 2, to: 2 };
}

/** The parts of the interval set at `index`, as the API laid them out. */
export const readPart = (
  session: CardioSession | undefined,
  index: number,
  kind?: 'work' | 'recovery',
) =>
  session?.parts.find((part) => part.block === index && (kind === undefined || part.kind === kind));

export const withRounds = (
  block: IntervalBlock,
  rounds: number,
  range: { min: number; max: number },
): IntervalBlock => ({
  ...block,
  rounds: Math.min(range.max, Math.max(range.min, Math.round(rounds))),
});

/** The blocks a request shows at once: those edited here, unless the API is to change them. */
export function blocksShown(
  request: CardioRequest,
  answer: CardioSession | undefined,
): readonly CardioBlock[] {
  const settled = request.add === undefined && request.move === undefined;
  return settled && request.blocks ? request.blocks : (answer?.blocks ?? request.blocks ?? []);
}

/** A slot with the sets of a built session in place of its own; the rest of it stays. */
export function slotWithSession<T extends object>(slot: T, session: CardioSession): T {
  const kept: T & { warmups?: unknown; sets?: unknown; extensions?: unknown } = { ...slot };
  delete kept.warmups;
  delete kept.sets;
  delete kept.extensions;
  return { ...kept, ...session.sets };
}
