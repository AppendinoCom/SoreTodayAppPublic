import type { CsvTable } from './csv-table.js';
import {
  EMPTY_SET,
  exerciseIn,
  isEmptySet,
  WorkoutCollector,
  type ForeignCardio,
  type ForeignHistory,
  type ForeignSet,
  type ForeignSetKind,
  type ForeignWeightUnit,
} from './foreign-history.js';
import {
  countOf,
  effortOf,
  kilogramsOf,
  metersOf,
  numberOf,
  secondsOf,
  textOf,
  weightUnitOf,
  type MomentReader,
} from './foreign-values.js';
import type { Cell } from './hevy-strong.js';

const KILOGRAM_COLUMNS = ['Weight (kg)', 'Weight (kgs)'];
const POUND_COLUMNS = ['Weight (lbs)', 'Weight (lb)'];

/** The unit of the file as a whole: of its first weight column, or the assumed one. */
function fileUnit(table: CsvTable, assumed: ForeignWeightUnit) {
  if (table.firstOf(KILOGRAM_COLUMNS)) return { unit: 'kg', isStated: true } as const;
  if (table.firstOf(POUND_COLUMNS)) return { unit: 'lb', isStated: true } as const;
  return { unit: assumed, isStated: table.has('Weight Unit') };
}

/** The weight of a row in kilograms, by its own unit where it has one. */
function rowKilograms(cell: Cell, unit: ForeignWeightUnit): number | null {
  const named =
    KILOGRAM_COLUMNS.map((column) => kilogramsOf(cell(column), 'kg')).find((kg) => kg !== null) ??
    POUND_COLUMNS.map((column) => kilogramsOf(cell(column), 'lb')).find((kg) => kg !== null);
  return named ?? kilogramsOf(cell('Weight'), weightUnitOf(cell('Weight Unit')) ?? unit);
}

function fitNotesSet(cell: Cell, unit: ForeignWeightUnit): ForeignSet {
  const kind = cell('Kind').toLowerCase();
  return {
    ...EMPTY_SET,
    kind: kind.includes('warm') ? 'warmup' : kind.includes('drop') ? 'drop' : 'working',
    weightKg: rowKilograms(cell, unit),
    reps: countOf(cell('Reps')),
    seconds: secondsOf(cell('Time')),
    meters: metersOf(cell('Distance'), cell('Distance Unit')),
    toFailure: kind.includes('fail'),
    note: textOf(cell('Comment')) ?? textOf(cell('Notes')),
  };
}

/**
 * FitNotes' CSV export, one row per set and one workout per day. The Android app writes `Date,
 * Exercise, Category, Weight, Weight Unit, Reps, Distance, Distance Unit, Time, Comment` (older
 * versions `Weight (kgs)` or `Weight (lbs)` without a unit column); FitNotes 2 on iOS both
 * `Weight (kg)` and `Weight (lbs)`, `Notes` and `Kind`, which tells warm-ups and drop sets from
 * working sets. Neither has a workout title or a duration.
 */
export function readFitNotes(
  table: CsvTable,
  moments: MomentReader,
  assumedUnit: ForeignWeightUnit,
): ForeignHistory {
  const { unit, isStated } = fileUnit(table, assumedUnit);
  const collector = new WorkoutCollector();
  for (const row of table.rows) {
    const cell: Cell = (name) => table.cell(row, name);
    const startedAt = moments.read(cell('Date'));
    const name = textOf(cell('Exercise'));
    const set = fitNotesSet(cell, unit);
    if (startedAt === null || name === null || isEmptySet(set)) {
      collector.skippedRows += 1;
      continue;
    }
    const date = cell('Date').split(/[ T]/)[0] ?? '';
    const workout = collector.workout(date, () => ({
      key: `fitnotes|${date}`,
      sourceId: null,
      startedAt,
      title: null,
      endedAt: null,
      note: null,
      exercises: [],
    }));
    exerciseIn(workout, name, textOf(cell('Category'))).sets.push(set);
  }
  return {
    format: 'fitNotes',
    workouts: collector.workouts,
    weightUnit: unit,
    isUnitStated: isStated,
    skippedRows: collector.skippedRows,
  };
}

const OWN_KINDS: ReadonlyMap<string, ForeignSetKind> = new Map([
  ['warmup', 'warmup'],
  ['working', 'working'],
  ['normal', 'working'],
  ['', 'working'],
  ['drop', 'drop'],
  ['dropset', 'drop'],
  ['partial', 'partial'],
  ['hold', 'hold'],
  ['myorep', 'myoRep'],
  ['extension', 'extension'],
]);

/** Metres to the centimetre; a distance without a unit is in kilometres. */
function ownMeters(value: string, unit: string): number | null {
  const number = numberOf(value);
  if (number === null || number <= 0) return null;
  const name = unit.trim().toLowerCase();
  const isMiles = ['mi', 'mile', 'miles'].includes(name);
  const isMeters = ['m', 'meter', 'meters', 'metres'].includes(name);
  return Math.round(number * (isMiles ? 1609.344 : isMeters ? 1 : 1000) * 100) / 100;
}

const STROKES = ['freestyle', 'breaststroke', 'backstroke', 'butterfly', 'mixed'];

function ownCardio(cell: Cell): ForeignCardio | null {
  const cardio: ForeignCardio = {};
  const take = (field: Exclude<keyof ForeignCardio, 'stroke'>, column: string, isWhole = true) => {
    const value = numberOf(cell(column));
    if (value !== null) cardio[field] = isWhole ? Math.round(value) : value;
  };
  take('incline', 'incline_percent', false);
  take('level', 'level', false);
  take('cadence', 'cadence');
  take('hr', 'heart_rate');
  take('kcal', 'calories');
  take('elev', 'elevation_m');
  take('pool', 'pool_length_m');
  take('laps', 'laps');
  if (STROKES.includes(cell('stroke'))) cardio.stroke = cell('stroke');
  take('effort', 'effort');
  return Object.keys(cardio).length === 0 ? null : cardio;
}

function ownSet(cell: Cell, unit: ForeignWeightUnit): ForeignSet | null {
  const kind = OWN_KINDS.get(
    cell('set_type')
      .toLowerCase()
      .replace(/[^a-z]/g, ''),
  );
  if (kind === undefined) return null;
  const rir = effortOf(cell('rir'), true);
  return {
    ...EMPTY_SET,
    kind,
    weightKg: kilogramsOf(cell('weight'), unit),
    weightText: textOf(cell('weight_text')),
    reps: countOf(cell('reps')),
    seconds: countOf(cell('seconds')),
    meters: ownMeters(cell('distance'), cell('distance_unit')),
    rir,
    rpe: rir === null ? effortOf(cell('rpe'), false) : null,
    restSeconds: countOf(cell('rest_seconds')),
    cardio: ownCardio(cell),
  };
}

/**
 * This app's own `workouts.csv` (`docs/CSV_EXPORT.md`), one row per set. Every row names its
 * weight and distance unit, and the effort is read as reps in reserve, from `rpe` only where `rir`
 * is empty.
 */
export function readSoreToday(table: CsvTable, moments: MomentReader): ForeignHistory {
  const collector = new WorkoutCollector();
  let known: ForeignWeightUnit | null = null;
  for (const row of table.rows) {
    const cell: Cell = (name) => table.cell(row, name);
    const startedAt = moments.read(cell('start_time'));
    const name = textOf(cell('exercise'));
    const unit = weightUnitOf(cell('weight_unit'));
    const set = ownSet(cell, unit ?? known ?? 'kg');
    if (startedAt === null || name === null || set === null || isEmptySet(set)) {
      collector.skippedRows += 1;
      continue;
    }
    known ??= unit;
    const id = textOf(cell('workout_id')) ?? cell('start_time');
    const workout = collector.workout(id, () => ({
      key: `soretoday|${id}`,
      sourceId: textOf(cell('workout_id')),
      startedAt,
      title: textOf(cell('workout_name')),
      endedAt: moments.read(cell('end_time')),
      note: null,
      exercises: [],
    }));
    const exercise = exerciseIn(workout, name);
    exercise.note ??= textOf(cell('exercise_notes'));
    exercise.sets.push(set);
  }
  return {
    format: 'soreToday',
    workouts: collector.workouts,
    weightUnit: known ?? 'kg',
    isUnitStated: true,
    skippedRows: collector.skippedRows,
  };
}
