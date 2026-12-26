import type { WeightUnit } from '../loads/lifter-unit.js';
import { CSV_BYTE_ORDER_MARK, csvNumber, csvRecord } from './csv-format.js';
import { shownWeight } from './workouts-csv.js';

/** `body_weight.csv` and `measurements.csv` (docs/CSV_EXPORT.md). */

const BODY_WEIGHT_COLUMNS = ['date', 'weight', 'unit'];
const MEASUREMENT_COLUMNS = ['date', 'kind', 'value', 'unit'];

const file = (columns: readonly string[], rows: readonly string[][]): string | null =>
  rows.length === 0 ? null : CSV_BYTE_ORDER_MARK + [columns, ...rows].map(csvRecord).join('');

const byDay = (a: { day: string }, b: { day: string }): number =>
  a.day < b.day ? -1 : a.day > b.day ? 1 : 0;

/** The weigh-ins, oldest first, in the lifter's unit; null for none. */
export const bodyWeightCsv = (
  weighIns: readonly { day: string; kilograms: number }[],
  unit: WeightUnit,
): string | null =>
  file(
    BODY_WEIGHT_COLUMNS,
    weighIns
      .toSorted(byDay)
      .map(({ day, kilograms }) => [day, csvNumber(shownWeight(kilograms, unit)), unit]),
  );

/**
 * The body measurements, oldest first and in the order of `kinds` within a day; lengths in cm or
 * inches as go with the weight unit, body fat in percent. Kinds this app does not know stay out.
 */
export function measurementsCsv(
  measurements: readonly { day: string; kind: string; value: number }[],
  unit: WeightUnit,
  kinds: readonly string[],
): string | null {
  const isInches = unit === 'lb';
  const known = measurements
    .filter(({ kind }) => kinds.includes(kind))
    .sort((a, b) => byDay(a, b) || kinds.indexOf(a.kind) - kinds.indexOf(b.kind));
  return file(
    MEASUREMENT_COLUMNS,
    known.map(({ day, kind, value }) => {
      const isLength = kind !== 'body_fat';
      const shown = isLength && isInches ? value / 2.54 : value;
      return [
        ...[day, kind, csvNumber(Math.round(shown * 10) / 10)],
        isLength ? (isInches ? 'in' : 'cm') : '%',
      ];
    }),
  );
}
