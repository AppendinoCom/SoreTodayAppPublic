/**
 * One part of a structured cardio session, in the shape a planned set stores it (the app's
 * `CardioSegment` and `CardioTarget`): a time or a distance, and how hard as `cardio`.
 */

export const SEGMENT_KINDS = ['warmup', 'steady', 'work', 'recovery', 'cooldown'] as const;
export type SegmentKind = (typeof SEGMENT_KINDS)[number];

export const GUIDED_INTENTS = ['fatBurn', 'endurance', 'tempo', 'intervals'] as const;
export type GuidedIntent = (typeof GUIDED_INTENTS)[number];

/** How hard a part is meant to be; fields this version does not know are kept as they came. */
export interface CardioTarget {
  kind: SegmentKind;
  /** 1 (very easy) to 10 (all out); stands for a heart-rate zone ({@link zoneOfEffort}). */
  effort: number;
  /** Seconds per kilometre, the faster end first. */
  pace?: [number, number];
  /** Treadmill grade in percent. */
  incline?: number;
  /** The top zone of a target that spans zones. */
  zoneTo?: number;
  /** What a guided session is for. */
  guide?: GuidedIntent;
  /** The number of the interval set the part belongs to. */
  block?: number;
  [key: string]: unknown;
}

export interface CardioSegment {
  seconds?: number;
  meters?: number;
  cardio: CardioTarget;
}

/** Zones a part asks to stay in, 1 to 5. */
export interface ZoneSpan {
  from: number;
  to: number;
}

/** The heart-rate zone (1 to 5) that goes with an effort of 1 to 10. */
export function zoneOfEffort(effort: number): number {
  if (effort <= 3) return 1;
  if (effort <= 5) return 2;
  if (effort <= 6) return 3;
  return effort <= 8 ? 4 : 5;
}

const EFFORT_OF_ZONE = [2, 4, 6, 7, 9] as const;

/** The effort that stands for a zone: the inverse of {@link zoneOfEffort}. */
export function effortOfZone(zone: number): number {
  return EFFORT_OF_ZONE[Math.min(5, Math.max(1, zone)) - 1] as number;
}

export function zoneSpanOf(target: CardioTarget): ZoneSpan {
  const from = zoneOfEffort(target.effort);
  const top = target.zoneTo;
  return { from, to: top === undefined || top < from ? from : Math.min(5, Math.max(1, top)) };
}

/** A target of zones `from` to `to`: the effort of the lowest and the span up to the top. */
export function zoneTarget(
  kind: SegmentKind,
  from: number,
  to: number,
  guide?: GuidedIntent,
): CardioTarget {
  return {
    kind,
    effort: effortOfZone(from),
    zoneTo: to,
    ...(guide === undefined ? {} : { guide }),
  };
}

const isKind = (value: unknown): value is SegmentKind =>
  typeof value === 'string' && (SEGMENT_KINDS as readonly string[]).includes(value);

/** A stored target; an unknown kind reads as a steady part and no effort as 5, as in the app. */
export function targetOf(stored: Readonly<Record<string, unknown>>): CardioTarget {
  const { effort, kind } = stored;
  return {
    ...stored,
    kind: isKind(kind) ? kind : 'steady',
    effort: typeof effort === 'number' ? Math.round(effort) : 5,
  };
}

/** Whether two parts are the same: time, distance and target. */
export function sameSegment(a: CardioSegment, b: CardioSegment): boolean {
  return a.seconds === b.seconds && a.meters === b.meters && sameJson(a.cardio, b.cardio);
}

/** Deep equality of JSON values; a key set to undefined counts as absent. */
export function sameJson(a: unknown, b: unknown): boolean {
  if (typeof a !== 'object' || typeof b !== 'object' || a === null || b === null) return a === b;
  const left = Object.entries(a).filter(([, value]) => value !== undefined);
  const right = new Map(Object.entries(b).filter(([, value]) => value !== undefined));
  return (
    left.length === right.size && left.every(([key, value]) => sameJson(value, right.get(key)))
  );
}

/** Seconds per kilometre a distance without a pace is counted at. */
const FALLBACK_PACE = 360;

/** How long a part will take: its time, or its distance at the middle of its pace range. */
export function segmentSeconds(segment: CardioSegment): number {
  if (segment.seconds !== undefined) return segment.seconds;
  const pace = segment.cardio.pace;
  const at = pace === undefined ? FALLBACK_PACE : (pace[0] + pace[1]) / 2;
  return Math.round(((segment.meters ?? 0) / 1000) * at);
}
