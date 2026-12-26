import { plannedSetsOf, type PlannedSet } from '../plan/planned-sets.js';
import { isRecord, type JsonRecord } from '../plan/program-day.js';
import { slotIdOf } from '../workout/sheet-types.js';
import {
  GUIDED_INTENTS,
  targetOf,
  zoneSpanOf,
  type CardioTarget,
  type GuidedIntent,
  type ZoneSpan,
} from './segment.js';

/**
 * How a guided session went (the app's `guidedResultOf`, `fixtures/guided-result.json`): what it
 * was for, and how long the heart rate stayed in range over its main parts.
 */
export interface GuidedResult {
  intent: GuidedIntent;
  /** Seconds in the zones each part asked for, and all with a heart rate. */
  inRange: number;
  measured: number;
}

interface DonePart {
  type: string;
  index: number;
  /** Seconds in heart-rate zones 1 to 5; null when nothing measured it. */
  zones: readonly number[] | null;
}

export interface DoneCardio {
  slotId: string | null;
  sets: readonly DonePart[];
}

const targetIn = (set: PlannedSet | undefined): CardioTarget | null =>
  isRecord(set?.['cardio']) ? targetOf(set['cardio']) : null;

function intentOf(planned: readonly PlannedSet[]): GuidedIntent | undefined {
  const guides = planned.map((set) => targetIn(set)?.guide);
  return guides.find((guide) => guide !== undefined && GUIDED_INTENTS.includes(guide));
}

const sumOf = (zones: readonly number[]): number => zones.reduce((sum, own) => sum + own, 0);

const inSpan = (zones: readonly number[], { from, to }: ZoneSpan): number =>
  sumOf(zones.slice(from - 1, to));

/** A logged set goes with the planned one of its type at its place among them. */
function rangeOf(planned: readonly PlannedSet[], sets: readonly DonePart[]) {
  const parts = sets.flatMap(({ type, index, zones }) => {
    const target = targetIn(planned.filter((set) => set.type === type)[index]);
    const isMain = target !== null && target.kind !== 'warmup' && target.kind !== 'cooldown';
    return isMain && zones !== null ? [{ zones, span: zoneSpanOf(target) }] : [];
  });
  return {
    inRange: parts.reduce((sum, { zones, span }) => sum + inSpan(zones, span), 0),
    measured: parts.reduce((sum, { zones }) => sum + sumOf(zones), 0),
  };
}

/** The first guided session with a measured heart rate; null without one. */
export function guidedResultOf(
  slots: readonly JsonRecord[],
  exercises: readonly DoneCardio[],
): GuidedResult | null {
  for (const { slotId, sets } of exercises) {
    const slot = slotId === null ? undefined : slots.find((each) => slotIdOf(each) === slotId);
    if (slot === undefined) continue;
    const planned = plannedSetsOf(slot);
    const intent = intentOf(planned);
    if (intent === undefined) continue;
    const range = rangeOf(planned, sets);
    if (range.measured > 0) return { intent, ...range };
  }
  return null;
}
