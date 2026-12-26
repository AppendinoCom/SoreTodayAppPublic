import { minuteWeight, weightByTime, type ZonePart } from '../cardio/intensity.js';
import {
  isRunning,
  modalityOfExercise,
  sessionMinutes,
  type ModalityId,
} from '../cardio/modality.js';
import { sumBy, type ExerciseInfo, type LogExercise, type LogWorkout } from './log.js';

/**
 * What a cardio session takes out of the muscles, in hard sets (the app's `cardio_load.dart`,
 * `cardio_muscles.dart` and `cardio_intensity.dart`). Pinned by `fixtures/muscle-recovery.json`.
 */

/** Minutes in zone 3 that tire the muscles doing the work as much as one hard set. */
const MINUTES_PER_SET = 12;
/** Metres of climb that add one hard set on the quads of a hike or a run. */
const CLIMB_PER_QUAD_SET = 400;
/** The most sets one session lays on a muscle: with the body carried at every step, or without. */
export const MAX_SETS = 6;
const MAX_SETS_LOW_IMPACT = 4;
const BEARS_WEIGHT = new Set<ModalityId>(['run', 'treadmill', 'jump-rope', 'walk', 'hike']);

/** The muscles a session of each activity works and how much of its load each takes. */
const PROFILES: Readonly<Record<ModalityId, Readonly<Record<string, number>>>> = {
  run: { Quads: 1, Calves: 1, Hamstrings: 0.7, Glutes: 0.7, 'Hip Flexors': 0.5 },
  treadmill: { Quads: 0.85, Calves: 0.85, Hamstrings: 0.6, Glutes: 0.6, 'Hip Flexors': 0.4 },
  rowing: {
    Quads: 0.5,
    Glutes: 0.5,
    Hamstrings: 0.4,
    Lats: 0.5,
    'Mid Back': 0.5,
    'Lower Back': 0.4,
    Biceps: 0.3,
    'Rear Delts': 0.3,
    Forearms: 0.3,
  },
  bike: { Quads: 0.55, Glutes: 0.35, Hamstrings: 0.25, Calves: 0.2 },
  'air-bike': {
    Quads: 0.6,
    Glutes: 0.35,
    Hamstrings: 0.25,
    Lats: 0.3,
    Chest: 0.3,
    'Front Delts': 0.25,
    Triceps: 0.25,
    Biceps: 0.2,
  },
  elliptical: { Quads: 0.45, Glutes: 0.4, Hamstrings: 0.3, Calves: 0.2 },
  stairs: { Quads: 0.8, Glutes: 0.8, Calves: 0.6, Hamstrings: 0.4 },
  'ski-erg': {
    Lats: 0.6,
    Triceps: 0.5,
    Abs: 0.5,
    'Mid Back': 0.3,
    'Lower Back': 0.3,
    Glutes: 0.3,
    Quads: 0.2,
    Hamstrings: 0.2,
  },
  'jump-rope': { Calves: 0.75, Quads: 0.4, Hamstrings: 0.2, Forearms: 0.2 },
  walk: { Quads: 0.25, Calves: 0.25, Glutes: 0.2, Hamstrings: 0.15 },
  swim: {
    Lats: 0.8,
    'Front Delts': 0.5,
    'Side Delts': 0.4,
    Triceps: 0.4,
    Chest: 0.3,
    Abs: 0.3,
    Quads: 0.1,
    Hamstrings: 0.1,
    Glutes: 0.1,
  },
  cycle: { Quads: 0.6, Glutes: 0.4, Hamstrings: 0.25, Calves: 0.2 },
  hike: { Quads: 0.7, Glutes: 0.7, Calves: 0.6, Hamstrings: 0.4 },
  other: { Quads: 0.5, Glutes: 0.4, Hamstrings: 0.4, Calves: 0.4, Abs: 0.2 },
};

function zoneParts(exercise: LogExercise): ZonePart[] {
  return exercise.sets.flatMap(({ cardio }) => {
    const zones = cardio?.zones;
    return Array.isArray(zones) && zones.length === 5
      ? zones.map((seconds, i) => ({ zone: i + 1, seconds: Math.round(seconds) }))
      : [];
  });
}

/** What one of its minutes weighs: by the time in each zone when it was measured. */
const intensityOf = (workout: LogWorkout, exercise: LogExercise): number =>
  weightByTime(zoneParts(exercise)) ?? minuteWeight(exercise.sets, workout.plan, exercise.slotId);

/**
 * What a cardio exercise took out of the body; null when it is no cardio (no known activity) or
 * nothing of it was logged, and its sets count as lifting.
 */
export function loggedLoad(
  workout: LogWorkout,
  exercise: LogExercise,
  info: ExerciseInfo,
): CardioLoad | null {
  const modality = modalityOfExercise(info);
  if (modality === null) return null;
  const seconds = sumBy(exercise.sets, (set) => set.seconds ?? 0);
  const meters = sumBy(exercise.sets, (set) => set.meters ?? 0);
  if (seconds === 0 && meters === 0) return null;
  const minutes = sessionMinutes(modality, seconds, meters);
  const climbed = sumBy(exercise.sets, ({ cardio }) => cardio?.elev ?? 0);
  return doseLoad(modality, minutes, intensityOf(workout, exercise), climbed);
}

/** The hard sets per muscle of it. */
export const cardioLoad = (
  workout: LogWorkout,
  exercise: LogExercise,
  info: ExerciseInfo,
): Map<string, number> | null => loggedLoad(workout, exercise, info)?.muscles ?? null;

/** What a cardio session takes out of the body, done or planned. */
export interface CardioLoad {
  /** The session in hard sets, before it is shared out over the muscles. */
  sets: number;
  /** Hard sets per muscle, each at most what one session of the activity can lay on it. */
  muscles: Map<string, number>;
}

/** The load of `minutes` of an activity, each weighing `weight`, with `climbed` metres of climb. */
export function doseLoad(
  modality: ModalityId,
  minutes: number,
  weight: number,
  climbed = 0,
): CardioLoad {
  const sets = (minutes * weight) / MINUTES_PER_SET;
  const cap = BEARS_WEIGHT.has(modality) ? MAX_SETS : MAX_SETS_LOW_IMPACT;
  const onQuads = modality === 'hike' || isRunning(modality) ? climbed / CLIMB_PER_QUAD_SET : 0;
  const muscles = new Map(
    Object.entries(PROFILES[modality]).map(([muscle, share]) => [
      muscle,
      Math.min(cap, sets * share + (muscle === 'Quads' ? onQuads : 0)),
    ]),
  );
  return { sets, muscles };
}
