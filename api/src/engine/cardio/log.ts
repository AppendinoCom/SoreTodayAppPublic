import { plannedSetsOf } from '../plan/planned-sets.js';
import { isRecord } from '../plan/program-day.js';
import { wasHard } from './intensity.js';
import type { CardioMetrics } from './metrics.js';
import { modalityOfExercise, type ModalityId } from './modality.js';
import { targetOf, zoneOfEffort } from './segment.js';

/** The cardio of the training log (the app's `cardio_log.dart`). */

/** A logged set as far as cardio reads it. */
export interface CardioSetFacts {
  seconds: number | null;
  meters: number | null;
  cardio: CardioMetrics | null;
}

/** An exercise of a workout with what the workout was planned as. */
export interface CardioLogEntry {
  workoutId: string;
  /** ISO moment. */
  startedAt: string;
  exerciseId: string;
  slotId: string | null;
  /** The plan the workout carries, when it is one of its own. */
  plan: unknown;
  sets: readonly CardioSetFacts[];
}

/** What tells which activity an exercise is. */
export interface ExerciseKind {
  name: string;
  libraryId: string | null;
  inputMode: string | null;
}

/** A stretch covered in one go: a whole session or one of its sets. */
export interface CardioEffort {
  meters: number;
  seconds: number;
  at: string;
  workoutId: string;
}

export interface CardioActivity {
  workoutId: string;
  exerciseId: string;
  at: string;
  modality: ModalityId;
  seconds: number;
  meters: number;
  isHard: boolean;
  efforts: CardioEffort[];
  /** Average heart rate over the sets that have one, by their time. */
  heartRate: number | null;
  zoneSeconds: number[] | null;
  /** The zone its plan aimed at most of the time. */
  targetZone: number | null;
}

/** Efforts are counted from this distance on. */
const EFFORT_METERS = 400;

/**
 * The cardio of the log, in its order: every exercise whose activity is known, logged by distance
 * or with a distance on a set, that has a time or a distance. Warm-ups count: a warm-up jog was
 * still run.
 */
export function cardioActivities(
  log: readonly CardioLogEntry[],
  kindOf: (exerciseId: string) => ExerciseKind | undefined,
): CardioActivity[] {
  return log.flatMap((entry) => {
    const kind = kindOf(entry.exerciseId);
    if (kind === undefined) return [];
    const modality = modalityOfExercise(kind);
    const isCardio = kind.inputMode === 'distance' || entry.sets.some((set) => set.meters !== null);
    if (modality === null || !isCardio) return [];
    const activity = activityOf(entry, modality);
    return activity === null ? [] : [activity];
  });
}

function activityOf(entry: CardioLogEntry, modality: ModalityId): CardioActivity | null {
  const { sets, workoutId, startedAt: at } = entry;
  const seconds = sumOf(sets, (set) => set.seconds);
  const meters = sumOf(sets, (set) => set.meters);
  if (seconds === 0 && meters === 0) return null;
  const efforts = plannedEfforts(entry);
  const zoneSeconds = zonesOf(sets);
  const felt = sets.flatMap((set) => set.cardio?.effort ?? []);
  return {
    workoutId,
    exerciseId: entry.exerciseId,
    at,
    modality,
    seconds,
    meters,
    isHard: wasHard({
      zoneSeconds,
      effort: felt.length > 0 ? Math.max(...felt) : null,
      plannedEfforts: efforts,
    }),
    efforts: effortsOf(sets, { seconds, meters }).map((effort) => ({ ...effort, at, workoutId })),
    heartRate: heartRateOf(sets),
    zoneSeconds,
    targetZone: mostCommonZone(efforts),
  };
}

const sumOf = (
  sets: readonly CardioSetFacts[],
  value: (set: CardioSetFacts) => number | null,
): number => sets.reduce((sum, set) => sum + (value(set) ?? 0), 0);

type Stretch = Pick<CardioEffort, 'meters' | 'seconds'>;

/** The whole session and, of several sets, each long enough to say something. */
function effortsOf(sets: readonly CardioSetFacts[], total: Stretch): Stretch[] {
  const parts = sets.map((set) => ({ meters: set.meters ?? 0, seconds: set.seconds ?? 0 }));
  return [total, ...(sets.length > 1 ? parts : [])].filter(
    ({ meters, seconds }) => meters >= EFFORT_METERS && seconds > 0,
  );
}

function zonesOf(sets: readonly CardioSetFacts[]): number[] | null {
  const zones = sets.flatMap((set) =>
    Array.isArray(set.cardio?.zones) && set.cardio.zones.length === 5 ? [set.cardio.zones] : [],
  );
  if (zones.length === 0) return null;
  return [0, 1, 2, 3, 4].map((zone) => zones.reduce((sum, own) => sum + (own[zone] ?? 0), 0));
}

/** The efforts the slot it was trained from asks for, when the workout carries its own plan. */
function plannedEfforts({ plan, slotId }: CardioLogEntry): number[] {
  const slots =
    isRecord(plan) && Array.isArray(plan['slots']) ? plan['slots'].filter(isRecord) : [];
  const slot = slots.find((candidate) => candidate['id'] === slotId);
  if (slot === undefined) return [];
  return plannedSetsOf(slot).flatMap((set) =>
    isRecord(set['cardio']) ? [targetOf(set['cardio']).effort] : [],
  );
}

/** The zone most of the efforts aim at; of two as common, the one met last. */
function mostCommonZone(efforts: readonly number[]): number | null {
  const count = new Map<number, number>();
  for (const effort of efforts) {
    const zone = zoneOfEffort(effort);
    count.set(zone, (count.get(zone) ?? 0) + 1);
  }
  let best: number | null = null;
  for (const [zone, times] of count) {
    if (best === null || times >= (count.get(best) ?? 0)) best = zone;
  }
  return best;
}

function heartRateOf(sets: readonly CardioSetFacts[]): number | null {
  let beats = 0;
  let time = 0;
  for (const set of sets) {
    const rate = set.cardio?.hr;
    if (typeof rate !== 'number') continue;
    const seconds = set.seconds ?? 60;
    beats += rate * seconds;
    time += seconds;
  }
  return time === 0 ? null : Math.round(beats / time);
}
