/**
 * A training history as another app exports it, read but not yet taken into the model
 * (`app/lib/domain/import/foreign_history.dart`).
 */

export const FOREIGN_FORMATS = ['hevy', 'strong', 'fitNotes', 'fitbod', 'soreToday'] as const;
export type ForeignFormat = (typeof FOREIGN_FORMATS)[number];

/** The other apps know the first three; this app's own export has every kind it logs. */
export type ForeignSetKind =
  'warmup' | 'working' | 'drop' | 'partial' | 'hold' | 'myoRep' | 'extension';

/** The unit the file's weights are in. */
export type ForeignWeightUnit = 'kg' | 'lb';

/** Incline, heart rate and the like of a cardio set, by the names the row keeps them under. */
export type ForeignCardio = Partial<
  Record<
    'incline' | 'level' | 'cadence' | 'hr' | 'kcal' | 'elev' | 'pool' | 'laps' | 'effort',
    number
  >
> & { stroke?: string };

/** One set as the file has it, in this app's units; null for what it does not say. */
export interface ForeignSet {
  kind: ForeignSetKind;
  weightKg: number | null;
  reps: number | null;
  seconds: number | null;
  meters: number | null;
  /** Effort as the file wrote it. */
  rpe: number | null;
  /** Reps in reserve, which only this app's own export writes; it wins over `rpe`. */
  rir: number | null;
  /** The file marks the set as taken to failure. */
  toFailure: boolean;
  note: string | null;
  /** What was used instead of a weight, such as the colour of a band. */
  weightText: string | null;
  /** Rest taken after the set. */
  restSeconds: number | null;
  cardio: ForeignCardio | null;
}

export const EMPTY_SET: ForeignSet = {
  kind: 'working',
  weightKg: null,
  reps: null,
  seconds: null,
  meters: null,
  rpe: null,
  rir: null,
  toFailure: false,
  note: null,
  weightText: null,
  restSeconds: null,
  cardio: null,
};

/** Whether the row measured nothing at all. */
export const isEmptySet = (set: ForeignSet): boolean =>
  !set.weightKg &&
  !set.reps &&
  !set.seconds &&
  !set.meters &&
  set.weightText === null &&
  set.cardio === null;

/** The sets of one exercise in a workout, under the name the file gives it. */
export interface ForeignExercise {
  name: string;
  /** What the file says it trains, such as `Chest` of FitNotes. */
  category: string | null;
  sets: ForeignSet[];
  note: string | null;
}

/** One workout of the file. */
export interface ForeignWorkout {
  /** The same in every export of the workout: the stable id of the imported one is made from it. */
  key: string;
  /** The id of the workout this app's own export was made from; null for another app. */
  sourceId: string | null;
  /** Milliseconds since the epoch, as every moment here. */
  startedAt: number;
  title: string | null;
  endedAt: number | null;
  note: string | null;
  exercises: ForeignExercise[];
}

/** The exercise called `name` in the workout, added when it is new. */
export function exerciseIn(
  workout: ForeignWorkout,
  name: string,
  category: string | null = null,
): ForeignExercise {
  const known = workout.exercises.find((exercise) => exercise.name === name);
  if (known) return known;
  const added: ForeignExercise = { name, category, sets: [], note: null };
  workout.exercises.push(added);
  return added;
}

/** Everything read from one file. */
export interface ForeignHistory {
  format: ForeignFormat;
  /** Oldest first. */
  workouts: ForeignWorkout[];
  /** The unit the weights were read in. */
  weightUnit: ForeignWeightUnit;
  /** Whether the file says its unit; when not, `weightUnit` is an assumption. */
  isUnitStated: boolean;
  /** Rows with no date, no exercise or nothing measured. */
  skippedRows: number;
  /**
   * Workouts that are nothing but a walk, where the app keeps every walk of the phone as a workout
   * of its own. Known also when they were left out of `workouts`.
   */
  walks?: readonly ForeignWorkout[];
}

/** The same history with its walks left out. */
export function withoutWalks(history: ForeignHistory): ForeignHistory {
  const walks = new Set(history.walks);
  return { ...history, workouts: history.workouts.filter((workout) => !walks.has(workout)) };
}

/**
 * Why a file cannot be read as the export the lifter said it is: nothing in it or only a header,
 * a column the format always has is not there, or not one row is a set.
 */
export type ForeignFileProblem = 'empty' | 'missingColumn' | 'noSets';

export class ForeignFileError extends Error {
  constructor(
    readonly format: ForeignFormat,
    readonly problem: ForeignFileProblem,
    /** The missing column, as the format names it, and another format the file looks like. */
    readonly about: { column?: string; looksLike?: ForeignFormat | undefined } = {},
  ) {
    super(`${format}: ${problem}${about.column ? ` (${about.column})` : ''}`);
    this.name = 'ForeignFileError';
  }
}

/** Collects workouts by their key as rows come in, in file order. */
export class WorkoutCollector {
  private readonly byKey = new Map<string, ForeignWorkout>();
  skippedRows = 0;

  /** The workout known by `key`, made by `create` the first time. */
  workout(key: string, create: () => ForeignWorkout): ForeignWorkout {
    const known = this.byKey.get(key);
    if (known) return known;
    const made = create();
    this.byKey.set(key, made);
    return made;
  }

  /** The workouts with at least one set, oldest first. */
  get workouts(): ForeignWorkout[] {
    return [...this.byKey.values()]
      .filter(({ exercises }) => exercises.some(({ sets }) => sets.length > 0))
      .sort((a, b) => a.startedAt - b.startedAt);
  }
}
