import type { AppBackup } from '../engine/backup/backup-format.js';
import { backupToBatch } from '../engine/backup/backup-to-rows.js';
import { TimeZone } from '../engine/calendar/time-zone.js';
import type { WeightUnit } from '../engine/loads/lifter-unit.js';
import { bodyWeightCsv, measurementsCsv } from '../engine/export/body-csv.js';
import {
  NoteIndex,
  workoutCsvRows,
  workoutsCsvHead,
  type CsvWorkout,
  type DistanceUnit,
} from '../engine/export/workouts-csv.js';
import { MEASUREMENT_KINDS, ROW_DATA } from '../model/rows.js';

/** The files of the shared cases (`fixtures/csv-export.json`), as lists of their records. */

const ZONE = 'Europe/Bratislava';
const WALL = /"(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d):(\d\d)"/g;

/** The backup with every moment on the wall clock of the zone turned into the moment it is. */
function placed(backup: unknown, zone: TimeZone): AppBackup {
  const text = JSON.stringify(backup).replace(WALL, (_all, ...parts: string[]) => {
    const [year = 0, month = 1, day = 1, hour = 0, minute = 0, second = 0] = parts
      .slice(0, 6)
      .map(Number);
    const moment = zone.momentOf([year, month - 1, day, hour, minute, second]);
    return JSON.stringify(new Date(moment).toISOString());
  });
  return JSON.parse(text) as AppBackup;
}

const recordsOf = (text: string | null): string[] | null =>
  text === null
    ? null
    : text
        .replace(/^\uFEFF/, '')
        .split('\r\n')
        .slice(0, -1);

export function csvFiles(
  source: unknown,
  { weightUnit, distanceUnit }: { weightUnit: WeightUnit; distanceUnit: DistanceUnit },
): Record<string, string[] | null> {
  const zone = new TimeZone(ZONE);
  const backup = placed(source, zone);
  const batch = backupToBatch(backup);
  const sets = (batch.logged_sets ?? []).map(({ data }) => ROW_DATA.logged_sets.parse(data));
  const exercises = (batch.workout_exercises ?? []).map(({ id, data }) => ({
    ...ROW_DATA.workout_exercises.parse(data),
    sets: sets.filter((set) => set.workout_exercise_id === id),
  }));
  const workouts = (batch.workouts ?? []).map(({ id, data }): CsvWorkout => ({
    ...ROW_DATA.workouts.parse(data),
    ...{ id, exercises: exercises.filter((exercise) => exercise.workout_id === id) },
  }));
  const context = {
    ...{ zone, weightUnit, distanceUnit },
    exerciseNames: new Map(backup.exercises.map(({ id, name }) => [id, name])),
    programs: new Map(
      backup.programs.map(({ program }) => {
        const { name, days, weeks } = ROW_DATA.programs.shape.document.parse(program);
        const named = new Map(days.map((day) => [day.id, day.name]));
        return [program.id, { name, days: named, hasWeeks: (weeks ?? []).length > 0 }];
      }),
    ),
    notes: new NoteIndex(
      (batch.exercise_notes ?? [])
        .map(({ data }) => ROW_DATA.exercise_notes.parse(data))
        .sort((a, b) => Date.parse(b.created_at) - Date.parse(a.created_at)),
    ),
  };
  const rows = workouts.map((workout) => workoutCsvRows(workout, context)).join('');
  const bodyOf = <C extends 'body_weights' | 'body_measurements'>(collection: C) =>
    (batch[collection] ?? []).map(({ data }) => data);
  return {
    'workouts.csv': recordsOf(rows === '' ? null : workoutsCsvHead() + rows),
    'body_weight.csv': recordsOf(
      bodyWeightCsv(
        bodyOf('body_weights').map((data) => ROW_DATA.body_weights.parse(data)),
        weightUnit,
      ),
    ),
    'measurements.csv': recordsOf(
      measurementsCsv(
        bodyOf('body_measurements').map((data) => ROW_DATA.body_measurements.parse(data)),
        weightUnit,
        MEASUREMENT_KINDS,
      ),
    ),
  };
}
