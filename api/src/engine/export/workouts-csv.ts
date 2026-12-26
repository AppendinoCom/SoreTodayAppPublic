import type { TimeZone } from '../calendar/time-zone.js';
import { POUNDS_PER_KILOGRAM, type WeightUnit } from '../loads/lifter-unit.js';
import { CSV_BYTE_ORDER_MARK, csvNumber, csvRecord } from './csv-format.js';

/**
 * `workouts.csv`, one row per logged set (docs/CSV_EXPORT.md; the app's `csv_export.dart`). The
 * reader of the file is `import/fitnotes-sore-today.ts`.
 */

export const WORKOUT_COLUMNS = [
  'workout_id',
  'start_time',
  'end_time',
  'duration_seconds',
  'workout_name',
  'program',
  'program_week',
  'exercise',
  'set_type',
  'set_order',
  'weight',
  'weight_unit',
  'weight_text',
  'reps',
  'rir',
  'rpe',
  'seconds',
  'distance',
  'distance_unit',
  'rest_seconds',
  'incline_percent',
  'level',
  'cadence',
  'heart_rate',
  'calories',
  'elevation_m',
  'pool_length_m',
  'laps',
  'stroke',
  'effort',
  'exercise_notes',
  'readiness',
] as const;

export const DISTANCE_UNITS = ['km', 'mi'] as const;
export type DistanceUnit = (typeof DISTANCE_UNITS)[number];

const METERS_IN: Readonly<Record<DistanceUnit, number>> = { km: 1000, mi: 1609.344 };

/** Where in a program run a workout or a note belongs; all null outside one. */
interface Position {
  program_id: string | null;
  cycle: number | null;
  week_number: number | null;
  day_id: string | null;
}

export interface CsvSet {
  type: string;
  set_index: number;
  weight: number | null;
  weight_text: string | null;
  reps: number | null;
  seconds: number | null;
  rir: number | null;
  rest_seconds_actual: number | null;
  meters: number | null;
  cardio: Readonly<Record<string, unknown>> | null;
}

export interface CsvWorkout extends Position {
  id: string;
  started_at: string;
  completed_at: string | null;
  paused_seconds: number;
  paused_at: string | null;
  name: string | null;
  plan: { name?: string | undefined } | null;
  readiness: { level: string } | null;
  /** In the order they were done, their sets in the order of a workout sheet. */
  exercises: readonly { exercise_id: string; sets: readonly CsvSet[] }[];
}

export interface CsvNote extends Position {
  exercise_id: string;
  body: string;
  created_at: string;
}

/** What a program says about its days. */
export interface CsvProgram {
  name: string;
  /** The names of its days, by id. */
  days: ReadonlyMap<string, string>;
  hasWeeks: boolean;
}

/** What the rows of every workout are written with. */
export interface CsvContext {
  zone: TimeZone;
  weightUnit: WeightUnit;
  distanceUnit: DistanceUnit;
  exerciseNames: ReadonlyMap<string, string>;
  programs: ReadonlyMap<string, CsvProgram>;
  notes: NoteIndex;
}

const samePosition = (a: Position, b: Position): boolean =>
  a.program_id !== null &&
  a.program_id === b.program_id &&
  a.cycle === b.cycle &&
  a.week_number === b.week_number &&
  a.day_id === b.day_id;

/** The lifter's notes by exercise, to find the ones of a workout. */
export class NoteIndex {
  private readonly byExercise = new Map<string, CsvNote[]>();

  constructor(notes: Iterable<CsvNote>) {
    for (const note of notes) {
      const known = this.byExercise.get(note.exercise_id);
      if (known) known.push(note);
      else this.byExercise.set(note.exercise_id, [note]);
    }
  }

  /** The notes written while the workout ran and those of its program day, one per line. */
  during(workout: CsvWorkout, exerciseId: string): string {
    const start = Date.parse(workout.started_at);
    const end = Date.parse(workout.completed_at ?? workout.started_at);
    return (this.byExercise.get(exerciseId) ?? [])
      .filter((note) => {
        const written = Date.parse(note.created_at);
        return (written >= start && written <= end) || samePosition(note, workout);
      })
      .map(({ body }) => body)
      .join('\n');
  }
}

/** Seconds trained, the pauses left out, as the app's `activeTime`. */
function durationOf({ started_at, completed_at, paused_seconds, paused_at }: CsvWorkout): string {
  if (completed_at === null) return '';
  const end = Date.parse(completed_at);
  const open = paused_at === null ? 0 : Math.max(0, end - Date.parse(paused_at));
  const active = end - Date.parse(started_at) - paused_seconds * 1000 - open;
  return String(Math.trunc(Math.max(0, active) / 1000));
}

/** The columns from `workout_id` to `program_week`. */
function workoutFields(workout: CsvWorkout, { zone, programs }: CsvContext): string[] {
  const program = workout.program_id === null ? undefined : programs.get(workout.program_id);
  const own = workout.name ?? workout.plan?.name;
  const day = workout.day_id === null ? undefined : program?.days.get(workout.day_id);
  const moment = (at: string | null) => (at === null ? '' : zone.textAt(Date.parse(at)));
  return [
    workout.id,
    moment(workout.started_at),
    moment(workout.completed_at),
    durationOf(workout),
    own || day || '',
    program?.name ?? '',
    program?.hasWeeks ? csvNumber(workout.week_number) : '',
  ];
}

/** A stored weight as the lifter sees it: pounds to one decimal. */
export const shownWeight = (kilograms: number, unit: WeightUnit): number =>
  unit === 'kg' ? kilograms : Math.round(kilograms * POUNDS_PER_KILOGRAM * 10) / 10;

const setTypeLabel = (type: string): string => (type === 'myoRep' ? 'myo_rep' : type);

/** The columns from `set_type` to `effort`. */
function setFields(set: CsvSet, { weightUnit, distanceUnit }: CsvContext): string[] {
  const { weight, meters, rir } = set;
  const cardio = (field: string) => {
    const value = set.cardio?.[field];
    return typeof value === 'number' ? csvNumber(value) : typeof value === 'string' ? value : '';
  };
  return [
    setTypeLabel(set.type),
    String(set.set_index + 1),
    weight === null ? '' : csvNumber(shownWeight(weight, weightUnit)),
    weight === null ? '' : weightUnit,
    set.weight_text ?? '',
    csvNumber(set.reps),
    csvNumber(rir),
    rir === null ? '' : csvNumber(10 - rir),
    csvNumber(set.seconds),
    meters === null ? '' : csvNumber(meters / METERS_IN[distanceUnit], 6),
    meters === null ? '' : distanceUnit,
    csvNumber(set.rest_seconds_actual),
    ...[
      'incline',
      'level',
      'cadence',
      'hr',
      'kcal',
      'elev',
      'pool',
      'laps',
      'stroke',
      'effort',
    ].map(cardio),
  ];
}

/** The start of the file: the byte order mark and the names of the columns. */
export const workoutsCsvHead = (): string => CSV_BYTE_ORDER_MARK + csvRecord(WORKOUT_COLUMNS);

/** The rows of one workout; empty when nothing was logged in it. */
export function workoutCsvRows(workout: CsvWorkout, context: CsvContext): string {
  const head = workoutFields(workout, context);
  const readiness = workout.readiness?.level ?? '';
  return workout.exercises
    .flatMap(({ exercise_id: id, sets }) => {
      if (sets.length === 0) return [];
      const name = context.exerciseNames.get(id) ?? id;
      const note = context.notes.during(workout, id);
      return sets.map((set) =>
        csvRecord([...head, name, ...setFields(set, context), note, readiness]),
      );
    })
    .join('');
}
