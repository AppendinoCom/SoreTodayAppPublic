/**
 * The ways to do cardio, as the app has them (`CardioModality`, `cardio_catalogue.dart`,
 * `cardio_equipment.dart`): one table, so every client offers the same activities and fields.
 */

/** How a pace is read: per km or mile, per 500 m, per 100 m, as a speed, or not at all. */
export type PaceStyle = 'perDistance' | 'per500m' | 'per100m' | 'speed' | 'none';

/** The number fields a finished session may be logged with, in the order they are asked for. */
export const NUMBER_METRICS = [
  'poolLength',
  'laps',
  'elevation',
  'incline',
  'level',
  'cadence',
  'strokeRate',
  'effort',
  'heartRate',
  'calories',
] as const;
export type NumberMetric = (typeof NUMBER_METRICS)[number];

export const SWIM_STROKES = [
  'freestyle',
  'breaststroke',
  'backstroke',
  'butterfly',
  'mixed',
] as const;
export type SwimStroke = (typeof SWIM_STROKES)[number];

/** What a planned activity of the lifter's own is (`ActivityType`). */
export type ActivityType =
  'run' | 'ride' | 'swim' | 'hike' | 'sport' | 'strength' | 'hardDay' | 'rest';

export const MODALITY_IDS = [
  'run',
  'treadmill',
  'rowing',
  'bike',
  'air-bike',
  'elliptical',
  'stairs',
  'ski-erg',
  'jump-rope',
  'walk',
  'swim',
  'cycle',
  'hike',
  'other',
] as const;
export type ModalityId = (typeof MODALITY_IDS)[number];

export interface Modality {
  id: ModalityId;
  name: string;
  paceStyle: PaceStyle;
  /** Covers a distance worth planning and logging. */
  hasDistance: boolean;
  /** The number fields of a finished session, in order. */
  metrics: readonly NumberMetric[];
  /** A swim also has its stroke. */
  hasStroke: boolean;
  /** The exercise a session of it is stored under. */
  exerciseId: string;
  /** The items of the equipment catalogue it is done on; empty needs none. */
  equipment: readonly string[];
  /** The type an activity of it is planned as. */
  activityType: ActivityType;
  /** How much a session takes out of the legs, 0 to 1. */
  legLoad: number;
  /** Minutes an easy kilometre takes; null without a usual pace. */
  easyMinutesPerKm: number | null;
  /** The length of a session when nothing says how long. */
  usualMinutes: number;
}

type Row = Omit<Modality, 'id' | 'exerciseId' | 'hasStroke' | 'equipment'> & {
  libraryId: string;
  equipment?: readonly string[];
};

const TABLE: Record<ModalityId, Row> = {
  run: {
    name: 'Run outside',
    paceStyle: 'perDistance',
    hasDistance: true,
    metrics: ['cadence', 'heartRate', 'calories'],
    libraryId: '0685',
    activityType: 'run',
    legLoad: 1,
    easyMinutesPerKm: 6,
    usualMinutes: 45,
  },
  treadmill: {
    name: 'Treadmill',
    paceStyle: 'perDistance',
    hasDistance: true,
    metrics: ['incline', 'cadence', 'heartRate', 'calories'],
    libraryId: 'cardio-treadmill',
    equipment: ['treadmill'],
    activityType: 'run',
    legLoad: 0.85,
    easyMinutesPerKm: 6,
    usualMinutes: 30,
  },
  rowing: {
    name: 'Rowing machine',
    paceStyle: 'per500m',
    hasDistance: true,
    metrics: ['level', 'strokeRate', 'heartRate', 'calories'],
    libraryId: 'cardio-rowing',
    equipment: ['rowing-machine'],
    activityType: 'sport',
    legLoad: 0.5,
    easyMinutesPerKm: 4.5,
    usualMinutes: 30,
  },
  bike: {
    name: 'Stationary bike',
    paceStyle: 'speed',
    hasDistance: true,
    metrics: ['level', 'cadence', 'heartRate', 'calories'],
    libraryId: 'cardio-bike',
    equipment: ['stationary-bike', 'spin-bike', 'recumbent-bike'],
    activityType: 'ride',
    legLoad: 0.55,
    easyMinutesPerKm: 2.4,
    usualMinutes: 30,
  },
  'air-bike': {
    name: 'Air bike',
    paceStyle: 'none',
    hasDistance: true,
    metrics: ['level', 'heartRate', 'calories'],
    libraryId: 'cardio-air-bike',
    equipment: ['air-bike'],
    activityType: 'ride',
    legLoad: 0.6,
    easyMinutesPerKm: null,
    usualMinutes: 30,
  },
  elliptical: {
    name: 'Elliptical',
    paceStyle: 'speed',
    hasDistance: true,
    metrics: ['level', 'heartRate', 'calories'],
    libraryId: 'cardio-elliptical',
    equipment: ['elliptical'],
    activityType: 'sport',
    legLoad: 0.45,
    easyMinutesPerKm: 5,
    usualMinutes: 30,
  },
  stairs: {
    name: 'Stair climber',
    paceStyle: 'none',
    hasDistance: false,
    metrics: ['level', 'heartRate', 'calories'],
    libraryId: 'cardio-stairs',
    equipment: ['stair-climber'],
    activityType: 'sport',
    legLoad: 0.8,
    easyMinutesPerKm: null,
    usualMinutes: 30,
  },
  'ski-erg': {
    name: 'Ski erg',
    paceStyle: 'per500m',
    hasDistance: true,
    metrics: ['strokeRate', 'heartRate', 'calories'],
    libraryId: 'cardio-ski-erg',
    equipment: ['ski-erg'],
    activityType: 'sport',
    legLoad: 0.3,
    easyMinutesPerKm: 4.5,
    usualMinutes: 30,
  },
  'jump-rope': {
    name: 'Jump rope',
    paceStyle: 'none',
    hasDistance: false,
    metrics: ['cadence', 'heartRate', 'calories'],
    libraryId: '2612',
    equipment: ['jump-rope'],
    activityType: 'sport',
    legLoad: 0.75,
    easyMinutesPerKm: null,
    usualMinutes: 30,
  },
  walk: {
    name: 'Walk',
    paceStyle: 'perDistance',
    hasDistance: true,
    metrics: ['incline', 'heartRate', 'calories'],
    libraryId: 'cardio-walk',
    activityType: 'hike',
    legLoad: 0.25,
    easyMinutesPerKm: 12,
    usualMinutes: 30,
  },
  swim: {
    name: 'Swim',
    paceStyle: 'per100m',
    hasDistance: true,
    metrics: ['poolLength', 'laps', 'heartRate', 'calories'],
    libraryId: 'cardio-swim',
    equipment: ['pool'],
    activityType: 'swim',
    legLoad: 0.1,
    easyMinutesPerKm: 25,
    usualMinutes: 45,
  },
  cycle: {
    name: 'Ride outside',
    paceStyle: 'speed',
    hasDistance: true,
    metrics: ['elevation', 'cadence', 'heartRate', 'calories'],
    libraryId: 'cardio-cycle',
    activityType: 'ride',
    legLoad: 0.6,
    easyMinutesPerKm: 2.4,
    usualMinutes: 60,
  },
  hike: {
    name: 'Hike',
    paceStyle: 'none',
    hasDistance: true,
    metrics: ['elevation', 'heartRate', 'calories'],
    libraryId: 'cardio-hike',
    activityType: 'hike',
    legLoad: 0.7,
    easyMinutesPerKm: 15,
    usualMinutes: 90,
  },
  other: {
    name: 'Other activity',
    paceStyle: 'none',
    hasDistance: false,
    metrics: ['effort', 'heartRate', 'calories'],
    libraryId: 'cardio-other',
    activityType: 'sport',
    legLoad: 0.5,
    easyMinutesPerKm: null,
    usualMinutes: 60,
  },
};

export const MODALITIES: readonly Modality[] = MODALITY_IDS.map((id) => {
  const { libraryId, equipment = [], ...row } = TABLE[id];
  return { id, exerciseId: `lib.${libraryId}`, equipment, hasStroke: id === 'swim', ...row };
});

const BY_ID = new Map<string, Modality>(MODALITIES.map((modality) => [modality.id, modality]));

export function modalityOf(id: ModalityId): Modality {
  return BY_ID.get(id) as Modality;
}

/** The modality with this stored id; null for anything the app does not know. */
export function knownModality(id: unknown): Modality | null {
  return typeof id === 'string' ? (BY_ID.get(id) ?? null) : null;
}

export const isRunning = (id: ModalityId): boolean => id === 'run' || id === 'treadmill';
/** Done outside: needs no equipment at all. */
export const isOutdoors = (id: ModalityId): boolean =>
  id === 'run' || id === 'walk' || id === 'cycle' || id === 'hike';
/** An outing of its own rather than gym cardio: never a block after lifting. */
export const isOuting = (id: ModalityId): boolean =>
  id === 'swim' || id === 'cycle' || id === 'hike' || id === 'other';

/** Whether two count together for paces and bests: running outside and on a treadmill do. */
export const sameFamily = (a: ModalityId, b: ModalityId): boolean =>
  a === b || (isRunning(a) && isRunning(b));

/** Entries of the exercise library that are a modality too. */
const LIBRARY: Readonly<Record<string, ModalityId>> = {
  '0684': 'treadmill',
  '0798': 'bike',
  '2138': 'bike',
  '2141': 'elliptical',
  '2331': 'elliptical',
  '2142': 'ski-erg',
  '2311': 'stairs',
  '3666': 'walk',
};
const BY_LIBRARY = new Map<string, ModalityId>([
  ...MODALITIES.map((m) => [m.exerciseId.slice('lib.'.length), m.id] as const),
  ...Object.entries(LIBRARY),
]);

const BY_NAME: readonly (readonly [RegExp, ModalityId])[] = [
  [/row/i, 'rowing'],
  [/treadmill/i, 'treadmill'],
  [/air ?bike|assault/i, 'air-bike'],
  [/bike|cycl|spin/i, 'bike'],
  [/ellipt|cross trainer/i, 'elliptical'],
  [/stair|stepmill/i, 'stairs'],
  [/ski/i, 'ski-erg'],
  [/rope/i, 'jump-rope'],
  [/swim/i, 'swim'],
  [/hike|hiking/i, 'hike'],
  [/walk/i, 'walk'],
  [/run|jog/i, 'run'],
];

/**
 * The modality an exercise is: by its library entry, else by its name when it is logged by
 * distance; null for anything else.
 */
export function modalityOfExercise(exercise: {
  libraryId: string | null;
  name: string;
  inputMode: string | null;
}): ModalityId | null {
  const known = exercise.libraryId === null ? undefined : BY_LIBRARY.get(exercise.libraryId);
  if (known !== undefined) return known;
  if (exercise.inputMode !== 'distance') return null;
  return BY_NAME.find(([pattern]) => pattern.test(exercise.name))?.[1] ?? null;
}

/** The minutes a session counts for: its time, for a run at least what its distance takes easily. */
export function sessionMinutes(modality: ModalityId, seconds: number, meters: number): number {
  const { easyMinutesPerKm: pace, usualMinutes } = modalityOf(modality);
  const byDistance = meters > 0 && pace !== null ? (meters / 1000) * pace : null;
  if (seconds <= 0) return byDistance ?? usualMinutes;
  const time = seconds / 60;
  return isRunning(modality) && byDistance !== null ? Math.max(time, byDistance) : time;
}
