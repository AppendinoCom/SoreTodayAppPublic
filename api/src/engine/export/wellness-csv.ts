import type { TimeZone } from '../calendar/time-zone.js';
import { hasWellnessData, type WellnessDayView } from '../wellness/wellness-days.js';
import { CSV_BYTE_ORDER_MARK, csvNumber, csvRecord } from './csv-format.js';

/**
 * `wellness.csv` (docs/CSV_EXPORT.md) with the columns of the app's file. Sleep, Readiness and
 * Strain are the ones the phone wrote for the day; a day it never wrote them for has none.
 */

const COLUMNS = [
  ...['date', 'bedtime', 'wake_time', 'asleep_min', 'in_bed_min', 'deep_min', 'rem_min'],
  ...['light_min', 'awake_min', 'awakenings', 'sleep_source', 'hrv_ms', 'hrv_kind'],
  ...['night_hr_bpm', 'resting_kind', 'respiratory_rate', 'spo2_pct', 'temperature_c'],
  ...['temperature_kind', 'steps', 'active_energy_kcal', 'vo2max', 'checkin_soreness'],
  ...['checkin_rested', 'checkin_stress', 'checkin_bedtime', 'checkin_wake_time'],
  ...['checkin_sleep_quality', 'checkin_resting_hr_bpm', 'checkin_hrv_ms', 'sleep_score'],
  ...['readiness', 'strain', 'readiness_answer'],
];

type Doc = Record<string, unknown>;

const docOf = (value: unknown): Doc =>
  typeof value === 'object' && value !== null ? (value as Doc) : {};
const number = (value: unknown, decimals = 0): string =>
  csvNumber(typeof value === 'number' ? value : null, decimals);
const text = (value: unknown): string => (typeof value === 'string' ? value : '');

function dayCells(values: Doc, zone: TimeZone): string[] {
  const night = docOf(values['sleep']);
  const moment = (at: unknown) => (typeof at === 'string' ? zone.textAt(Date.parse(at)) : '');
  return [
    ...[moment(night['start']), moment(night['end'])],
    ...['asleepMinutes', 'inBedMinutes', 'deepMinutes', 'remMinutes', 'lightMinutes'].map((key) =>
      number(night[key]),
    ),
    ...[number(night['awakeMinutes']), number(night['awakenings']), text(night['source'])],
    ...[number(values['hrv'], 1), text(values['hrvKind'])],
    ...[number(values['nightHr'], 1), text(values['restingKind'])],
    ...[number(values['respiratoryRate'], 1), number(values['spo2'], 1)],
    ...[number(values['temperature'], 2), text(values['temperatureKind'])],
    ...[number(values['steps']), number(values['activeEnergy']), number(values['vo2max'], 1)],
  ];
}

const checkInCells = (answers: Doc): string[] => [
  ...[number(answers['soreness']), number(answers['rested']), number(answers['stress'])],
  ...[text(answers['bedtime']), text(answers['wakeTime']), number(answers['sleepQuality'])],
  ...[number(answers['restingHr']), number(answers['hrv'], 1)],
];

/**
 * One row a day with something from the health store or a check-in, oldest first; null with no such
 * day. A day with the phone's numbers alone makes no row, nor does an answer alone.
 */
export function wellnessCsv(days: readonly WellnessDayView[], zone: TimeZone): string | null {
  const rows = days
    .filter((day) => day.check_in !== null || hasWellnessData(day.values))
    .toSorted((a, b) => a.day.localeCompare(b.day))
    .map(({ day, values, scores, check_in: checkIn, plan }) => [
      ...[day, ...dayCells(values, zone), ...checkInCells(checkIn ?? {})],
      ...[number(scores?.['sleep']), number(scores?.['readiness'])],
      ...[number(docOf(scores?.['strain'])['value']), plan?.choice ?? ''],
    ]);
  return rows.length === 0
    ? null
    : CSV_BYTE_ORDER_MARK + [COLUMNS, ...rows].map(csvRecord).join('');
}
