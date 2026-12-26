import type { TimeZone } from '../calendar/time-zone.js';
import { CsvTable } from './csv-table.js';
import { readFitbod } from './fitbod.js';
import { readFitNotes, readSoreToday } from './fitnotes-sore-today.js';
import {
  ForeignFileError,
  type ForeignFormat,
  type ForeignHistory,
  type ForeignWeightUnit,
} from './foreign-history.js';
import { MomentReader } from './foreign-values.js';
import { readHevy, readStrong } from './hevy-strong.js';

/** Columns a format always has; of each entry any name will do and messages give the first. */
const REQUIRED: Readonly<Record<ForeignFormat, readonly (readonly string[])[]>> = {
  hevy: [['start_time'], ['exercise_title'], ['set_type'], ['weight_kg', 'weight_lbs'], ['reps']],
  strong: [
    ['Date'],
    ['Exercise Name'],
    ['Set Order'],
    ['Weight', 'Weight (kg)', 'Weight (lbs)'],
    ['Reps'],
  ],
  fitNotes: [['Date'], ['Exercise'], ['Category'], ['Reps']],
  fitbod: [['Date'], ['Exercise'], ['Reps'], ['Weight(kg)'], ['isWarmup']],
  soreToday: [['workout_id'], ['start_time'], ['exercise'], ['set_type'], ['weight'], ['reps']],
};

/** The format whose columns the file has, if any. */
export function detectFormat(table: CsvTable): ForeignFormat | undefined {
  const hasAll = (...names: string[]) => names.every((name) => table.has(name));
  if (hasAll('workout_id', 'set_type')) return 'soreToday';
  if (hasAll('exercise_title', 'start_time')) return 'hevy';
  if (hasAll('Exercise Name', 'Set Order')) return 'strong';
  if (hasAll('isWarmup', 'multiplier')) return 'fitbod';
  if (hasAll('Exercise', 'Category', 'Date')) return 'fitNotes';
  return undefined;
}

function checkColumns(format: ForeignFormat, table: CsvTable): void {
  const missing = REQUIRED[format].find((names) => table.firstOf(names) === undefined)?.[0];
  if (missing === undefined) return;
  const looksLike = detectFormat(table);
  throw new ForeignFileError(format, 'missingColumn', {
    column: missing,
    looksLike: looksLike === format ? undefined : looksLike,
  });
}

export interface ReadOptions {
  /** The clock the file's moments are on: the app takes its phone's. */
  zone: Pick<TimeZone, 'momentOf'>;
  /** The unit of weights in a file that does not say it. */
  assumedUnit: ForeignWeightUnit;
  /** More rows than this are refused. */
  maxRows?: number;
}

/**
 * Reads `text` as an export of `format` (`app/lib/domain/import/foreign_reader.dart`). Throws a
 * {@link ForeignFileError} the lifter can act on when the file is not that export.
 */
export function readForeignHistory(
  format: ForeignFormat,
  text: string,
  { zone, assumedUnit, maxRows }: ReadOptions,
): ForeignHistory {
  const table = CsvTable.parse(text, maxRows);
  if (table.rows.length === 0) throw new ForeignFileError(format, 'empty');
  checkColumns(format, table);
  const moments = new MomentReader(zone);
  const read = {
    hevy: () => readHevy(table, moments),
    strong: () => readStrong(table, moments, assumedUnit),
    fitNotes: () => readFitNotes(table, moments, assumedUnit),
    fitbod: () => readFitbod(table, moments),
    soreToday: () => readSoreToday(table, moments),
  } satisfies Record<ForeignFormat, () => ForeignHistory>;
  const history = read[format]();
  if (history.workouts.length === 0) throw new ForeignFileError(format, 'noSets');
  return history;
}
