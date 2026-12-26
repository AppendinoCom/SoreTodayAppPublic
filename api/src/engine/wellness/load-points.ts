import { minuteWeight, weightOfZone, type ZonePart } from '../cardio/intensity.js';
import type { ExerciseKind } from '../cardio/log.js';
import type { CardioMetrics } from '../cardio/metrics.js';
import { modalityOfExercise, sessionMinutes, type ModalityId } from '../cardio/modality.js';

/**
 * How much training took out of the lifter, in load points: one is a minute of cardio in zone 3
 * (docs/WELLNESS.md 4.1; the app's `load_points.dart`, `cardio_intensity.dart` and
 * `loggedCardioDose`). Pinned by `fixtures/tonight.json`.
 */

/** Points of a working set of lifting, and of an easy one. */
const HARD_SET = 3;
const EASY_SET = 1.5;
/** A set left this many repetitions from failure or more is easy. */
const EASY_SET_RIR = 4;

export interface LoadSet {
  type: string;
  reps: number | null;
  weight: number | null;
  weightText: string | null;
  seconds: number | null;
  meters: number | null;
  rir: number | null;
  cardio: CardioMetrics | null;
}

/** An exercise as it was done, with the plan the workout carries when it is one of its own. */
export interface LoadEntry {
  exerciseId: string;
  slotId: string | null;
  plan: unknown;
  sets: readonly LoadSet[];
}

const sum = <T>(items: readonly T[], value: (item: T) => number): number =>
  items.reduce((total, item) => total + value(item), 0);

/** The load points of what was done; an exercise that is not known counts for nothing. */
export function loadPoints(
  done: readonly LoadEntry[],
  kindOf: (exerciseId: string) => ExerciseKind | undefined,
): number {
  return sum(done, (entry) => {
    const kind = kindOf(entry.exerciseId);
    if (kind === undefined) return 0;
    const modality = modalityOfExercise(kind);
    return (modality === null ? null : cardioPoints(entry, modality)) ?? liftingPoints(entry.sets);
  });
}

const isWorkSet = (set: LoadSet): boolean =>
  set.type !== 'warmup' &&
  (set.reps !== null ||
    set.weight !== null ||
    set.weightText !== null ||
    set.meters !== null ||
    (set.seconds !== null && set.type !== 'hold'));

const liftingPoints = (sets: readonly LoadSet[]): number =>
  sum(sets.filter(isWorkSet), (set) =>
    set.rir !== null && set.rir >= EASY_SET_RIR ? EASY_SET : HARD_SET,
  );

/** Its minutes by their zones, else by how hard it was; null without a time or a distance. */
function cardioPoints(entry: LoadEntry, modality: ModalityId): number | null {
  const seconds = sum(entry.sets, (set) => set.seconds ?? 0);
  const meters = sum(entry.sets, (set) => set.meters ?? 0);
  if (seconds === 0 && meters === 0) return null;
  const zones = recordedZones(entry.sets);
  if (zones.some((part) => part.seconds > 0))
    return sum(zones, (part) => (part.seconds / 60) * weightOfZone(part.zone));
  const weight = minuteWeight(entry.sets, entry.plan, entry.slotId);
  return sessionMinutes(modality, seconds, meters) * weight;
}

const recordedZones = (sets: readonly LoadSet[]): ZonePart[] =>
  sets.flatMap(({ cardio }) =>
    Array.isArray(cardio?.zones) && cardio.zones.length === 5
      ? cardio.zones.map((seconds, i) => ({ zone: i + 1, seconds }))
      : [],
  );
