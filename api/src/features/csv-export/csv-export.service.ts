import { setImmediate } from 'node:timers/promises';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { TimeZone } from '../../engine/calendar/time-zone.js';
import { bodyWeightCsv, measurementsCsv } from '../../engine/export/body-csv.js';
import {
  NoteIndex,
  workoutCsvRows,
  workoutsCsvHead,
  type DistanceUnit,
} from '../../engine/export/workouts-csv.js';
import { wellnessCsv } from '../../engine/export/wellness-csv.js';
import type { WeightUnit } from '../../engine/loads/lifter-unit.js';
import type { WellnessDayView } from '../../engine/wellness/wellness-days.js';
import { MEASUREMENT_KINDS } from '../../model/rows.js';
import type { CsvExportRepository } from './csv-export.repository.js';
import type { CsvFileId } from './csv-export.schemas.js';

/** Workouts read and written in one go: other requests are answered between two of them. */
const WORKOUTS_AT_ONCE = 200;

export interface CsvExportDeps {
  scope: UserScope;
  repository: CsvExportRepository;
  /** The names of these exercises, of the lifter's or the library's; unknown ones are left out. */
  names(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, string>>;
  /** Every day of wellness, with the numbers the phone wrote and the lifter's answers. */
  wellness(trx: UserTransaction): Promise<WellnessDayView[]>;
  /** The units the lifter sees. */
  units(trx: UserTransaction): Promise<{ weight: WeightUnit; distance: DistanceUnit }>;
}

export interface CsvExportService {
  /** The text of one file; null when it would have no row. */
  file(userId: string, file: CsvFileId, timeZone: string): Promise<string | null>;
}

export function createCsvExportService(deps: CsvExportDeps): CsvExportService {
  const { repository } = deps;

  async function workouts(trx: UserTransaction, timeZone: string): Promise<string | null> {
    const ids = await repository.workoutIds(trx);
    if (ids.length === 0) return null;
    const { weight, distance } = await deps.units(trx);
    const context = {
      zone: new TimeZone(timeZone),
      ...{ weightUnit: weight, distanceUnit: distance },
      exerciseNames: await deps.names(trx, await repository.exerciseIds(trx)),
      programs: await repository.programs(trx),
      notes: new NoteIndex(await repository.notes(trx)),
    };
    const parts = [workoutsCsvHead()];
    for (let at = 0; at < ids.length; at += WORKOUTS_AT_ONCE) {
      const part = await repository.workouts(trx, ids.slice(at, at + WORKOUTS_AT_ONCE));
      parts.push(...part.map((workout) => workoutCsvRows(workout, context)));
      await setImmediate();
    }
    return parts.join('');
  }

  const write: Record<
    CsvFileId,
    (trx: UserTransaction, timeZone: string) => Promise<string | null>
  > = {
    workouts,
    'body-weight': async (trx) =>
      bodyWeightCsv(await repository.body(trx, 'body_weights'), (await deps.units(trx)).weight),
    measurements: async (trx) =>
      measurementsCsv(
        await repository.body(trx, 'body_measurements'),
        (await deps.units(trx)).weight,
        MEASUREMENT_KINDS,
      ),
    wellness: async (trx, timeZone) =>
      wellnessCsv(await deps.wellness(trx), new TimeZone(timeZone)),
  };

  return {
    file: (userId, file, timeZone) => deps.scope(userId, (trx) => write[file](trx, timeZone)),
  };
}
