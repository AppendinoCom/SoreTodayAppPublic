import type { FastifyInstance } from 'fastify';
import type { DeletedEraser, RowWriter } from './db/row-writer.js';
import type { UserScope, UserTransaction } from './db/user-scope.js';
import type { DistanceUnit } from './engine/export/workouts-csv.js';
import type { WeightUnit } from './engine/loads/lifter-unit.js';
import { createBackupRepository } from './features/backup/backup.repository.js';
import { registerBackupRoutes } from './features/backup/backup.routes.js';
import { createBackupService } from './features/backup/backup.service.js';
import { createCsvExportRepository } from './features/csv-export/csv-export.repository.js';
import { registerCsvExportRoutes } from './features/csv-export/csv-export.routes.js';
import { createCsvExportService } from './features/csv-export/csv-export.service.js';
import { createDataDeletionRepository } from './features/data-deletion/data-deletion.repository.js';
import { registerDataDeletionRoutes } from './features/data-deletion/data-deletion.routes.js';
import { createDataDeletionService } from './features/data-deletion/data-deletion.service.js';
import type { ExerciseCatalog } from './features/exercises/exercise-catalog.service.js';
import { createExercisesRepository } from './features/exercises/exercises.repository.js';
import { createHistoryImportRepository } from './features/history-import/history-import.repository.js';
import { registerHistoryImportRoutes } from './features/history-import/history-import.routes.js';
import { createHistoryImportService } from './features/history-import/history-import.service.js';
import { registerOldAppImportRoutes } from './features/history-import/old-app/old-app.routes.js';
import { createOldAppImportService } from './features/history-import/old-app/old-app.service.js';
import { createSettingsRepository } from './features/settings/settings.repository.js';
import type { ExerciseLibrary } from './library/exercise-library.js';
import { createWellnessRepository } from './features/wellness/wellness.repository.js';
import { readEveryWellnessDay } from './features/wellness/wellness.service.js';

/**
 * The part of the composition root for the lifter's data as a whole: taken in from files, given
 * out into them, and deleted.
 */

interface DataDeps {
  scope: UserScope;
  writer: RowWriter;
  now: () => Date;
  newId: () => string;
  isManaged: (userId: string) => Promise<boolean>;
  library: ExerciseLibrary;
  catalog: ExerciseCatalog;
}

/** The units the lifter sees; the distance goes with the weight until they pick one (as the app). */
async function unitsOf(
  trx: UserTransaction,
): Promise<{ weight: WeightUnit; distance: DistanceUnit }> {
  const rows = await createSettingsRepository().byIds(trx, ['weightUnit', 'distanceUnit']);
  const values = new Map(rows.map(({ id, data }) => [id, data.value]));
  const weight = values.get('weightUnit') === 'lb' ? 'lb' : 'kg';
  const picked = values.get('distanceUnit');
  const usual = weight === 'lb' ? 'mi' : 'km';
  return { weight, distance: picked === 'km' || picked === 'mi' ? picked : usual };
}

export function createDataServices(
  { library, catalog, ...context }: DataDeps,
  eraser: DeletedEraser,
) {
  const { scope, writer, now } = context;
  const names = async (trx: UserTransaction, ids: readonly string[]) =>
    new Map([...(await catalog.facts(trx, ids))].map(([id, { name }]) => [id, name]));
  const wellness = createWellnessRepository();
  return {
    backup: createBackupService(scope, createBackupRepository(), now, writer),
    historyImport: createHistoryImportService({
      ...context,
      repository: createHistoryImportRepository(),
      library: library.all,
      exercises: createExercisesRepository().list,
      names,
      weightUnit: async (trx) => (await unitsOf(trx)).weight,
    }),
    oldAppImport: createOldAppImportService({
      ...{ scope, writer, now, newId: context.newId },
      repository: createHistoryImportRepository(),
    }),
    csvExport: createCsvExportService({
      ...{ scope, names, units: unitsOf },
      repository: createCsvExportRepository(),
      wellness: (trx) => readEveryWellnessDay(trx, wellness),
    }),
    dataDeletion: createDataDeletionService({
      ...{ scope, writer, eraser, now, isManaged: context.isManaged },
      repository: createDataDeletionRepository(),
    }),
  };
}

export function registerData(
  app: FastifyInstance,
  services: ReturnType<typeof createDataServices>,
): void {
  registerBackupRoutes(app, services.backup);
  registerHistoryImportRoutes(app, services.historyImport);
  registerOldAppImportRoutes(app, services.oldAppImport);
  registerCsvExportRoutes(app, services.csvExport);
  registerDataDeletionRoutes(app, services.dataDeletion);
}
