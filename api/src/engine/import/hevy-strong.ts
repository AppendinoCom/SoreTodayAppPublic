import type { CsvTable } from './csv-table.js';
import {
  EMPTY_SET,
  exerciseIn,
  isEmptySet,
  WorkoutCollector,
  type ForeignHistory,
  type ForeignSet,
  type ForeignSetKind,
  type ForeignWeightUnit,
  type ForeignWorkout,
} from './foreign-history.js';
import {
  countOf,
  effortOf,
  kilogramsOf,
  metersOf,
  secondsOf,
  textOf,
  weightUnitOf,
  type MomentReader,
} from './foreign-values.js';

export type Cell = (name: string) => string;

const HEVY_KINDS: ReadonlyMap<string, ForeignSetKind> = new Map([
  ['warmup', 'warmup'],
  ['warm_up', 'warmup'],
  ['warm-up', 'warmup'],
  ['dropset', 'drop'],
  ['drop_set', 'drop'],
  ['drop', 'drop'],
]);

function hevySet(cell: Cell, unit: ForeignWeightUnit): ForeignSet {
  const type = cell('set_type').toLowerCase();
  const kind = HEVY_KINDS.get(type) ?? 'working';
  return {
    ...EMPTY_SET,
    kind,
    weightKg: kilogramsOf(cell(unit === 'kg' ? 'weight_kg' : 'weight_lbs'), unit),
    reps: countOf(cell('reps')),
    seconds: countOf(cell('duration_seconds')),
    meters:
      cell('distance_km') === ''
        ? metersOf(cell('distance_miles'), 'mi')
        : metersOf(cell('distance_km'), 'km'),
    rpe: kind === 'warmup' ? null : effortOf(cell('rpe'), false),
    toFailure: type === 'failure',
  };
}

/**
 * Hevy's "Export workouts" file, one row per set: `title, start_time, end_time, description,
 * exercise_title, superset_id, exercise_notes, set_index, set_type, weight_kg, reps, distance_km,
 * duration_seconds, rpe`. A lifter who uses pounds gets `weight_lbs` and `distance_miles` instead.
 */
export function readHevy(table: CsvTable, moments: MomentReader): ForeignHistory {
  const unit = table.has('weight_kg') ? 'kg' : 'lb';
  const collector = new WorkoutCollector();
  for (const row of table.rows) {
    const cell: Cell = (name) => table.cell(row, name);
    const startedAt = moments.read(cell('start_time'));
    const name = textOf(cell('exercise_title'));
    const set = hevySet(cell, unit);
    if (startedAt === null || name === null || isEmptySet(set)) {
      collector.skippedRows += 1;
      continue;
    }
    const title = textOf(cell('title'));
    const key = `hevy|${cell('start_time')}|${title ?? ''}`;
    const workout = collector.workout(key, () => ({
      key,
      sourceId: null,
      startedAt,
      title,
      endedAt: moments.read(cell('end_time')),
      note: textOf(cell('description')),
      exercises: [],
    }));
    const exercise = exerciseIn(workout, name);
    exercise.note ??= textOf(cell('exercise_notes'));
    exercise.sets.push(set);
  }
  return {
    format: 'hevy',
    workouts: collector.workouts,
    weightUnit: unit,
    isUnitStated: true,
    skippedRows: collector.skippedRows,
  };
}

/** Which columns of Strong's two shapes the file has. */
interface StrongColumns {
  weight: string;
  weightUnit: ForeignWeightUnit;
  isUnitStated: boolean;
  distance: string;
  distanceUnit: string;
}

function strongColumns(table: CsvTable, assumed: ForeignWeightUnit): StrongColumns {
  const weight = table.firstOf(['Weight (kg)', 'Weight (lbs)', 'Weight']) ?? 'Weight';
  const stated = weightUnitOf(weight);
  const weightUnit = stated ?? assumed;
  const distances = ['Distance (meters)', 'Distance (km)', 'Distance (mi)', 'Distance (miles)'];
  const distance = table.firstOf(distances) ?? 'Distance';
  return {
    weight,
    weightUnit,
    isUnitStated: stated !== null,
    distance,
    // Without a unit in the name, distances are in the lifter's units.
    distanceUnit: /\((\w+)\)/.exec(distance)?.[1] ?? (weightUnit === 'lb' ? 'miles' : 'km'),
  };
}

const STRONG_KINDS: ReadonlyMap<string, ForeignSetKind> = new Map([
  ['W', 'warmup'],
  ['D', 'drop'],
  ['F', 'working'],
]);

/** The set of a row; null for a row that is no set (`Rest Timer`, `Note`). */
function strongSet(cell: Cell, columns: StrongColumns): ForeignSet | null {
  const order = cell('Set Order').toUpperCase();
  const kind = STRONG_KINDS.get(order) ?? (/^[+-]?\d+$/.test(order) ? 'working' : null);
  if (kind === null) return null;
  const set: ForeignSet = {
    ...EMPTY_SET,
    kind,
    weightKg: kilogramsOf(cell(columns.weight), columns.weightUnit),
    reps: countOf(cell('Reps')),
    seconds: countOf(cell('Seconds')),
    meters: metersOf(cell(columns.distance), columns.distanceUnit),
    rpe: kind === 'warmup' ? null : effortOf(cell('RPE'), false),
    toFailure: order === 'F',
    note: textOf(cell('Notes')),
  };
  return isEmptySet(set) ? null : set;
}

function strongWorkout(cell: Cell, startedAt: number): ForeignWorkout {
  const seconds = secondsOf(cell('Duration (sec)') || cell('Duration'));
  return {
    key: `strong|${cell('Date')}|${cell('Workout Name')}`,
    sourceId: null,
    startedAt,
    title: textOf(cell('Workout Name')),
    endedAt: seconds === null ? null : startedAt + seconds * 1000,
    note: textOf(cell('Workout Notes')),
    exercises: [],
  };
}

/**
 * Strong's "Export data" file, one row per set. Older apps write commas, the lifter's units and
 * the duration as `1h 5m`; newer ones semicolons, `Workout #`, units in the names of the columns
 * and the duration in seconds. `Set Order` is the set's number, `W` for a warm-up, `D` for a drop
 * set and `F` for a set to failure; rows that are no set only bring their note.
 */
export function readStrong(
  table: CsvTable,
  moments: MomentReader,
  assumedUnit: ForeignWeightUnit,
): ForeignHistory {
  const columns = strongColumns(table, assumedUnit);
  const collector = new WorkoutCollector();
  for (const row of table.rows) {
    const cell: Cell = (name) => table.cell(row, name);
    const startedAt = moments.read(cell('Date'));
    const name = textOf(cell('Exercise Name'));
    if (startedAt === null || name === null) {
      collector.skippedRows += 1;
      continue;
    }
    const number = cell('Workout #');
    const place = number ? `#${number}|${cell('Date')}` : `${cell('Date')}|${cell('Workout Name')}`;
    const workout = collector.workout(place, () => strongWorkout(cell, startedAt));
    const set = strongSet(cell, columns);
    const note = textOf(cell('Notes'));
    if (set) exerciseIn(workout, name).sets.push(set);
    else if (note) exerciseIn(workout, name).note ??= note;
    else collector.skippedRows += 1;
  }
  return {
    format: 'strong',
    workouts: collector.workouts,
    weightUnit: columns.weightUnit,
    isUnitStated: columns.isUnitStated,
    skippedRows: collector.skippedRows,
  };
}
