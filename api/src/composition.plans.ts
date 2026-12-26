import type { FastifyInstance } from 'fastify';
import type { Config } from './config.js';
import type { ServiceOptions, WriteContext } from './composition.shared.js';
import { createPlanCatalogRepository } from './features/plan-catalog/plan-catalog.repository.js';
import { registerPlanCatalogRoutes } from './features/plan-catalog/plan-catalog.routes.js';
import { createPlanCatalogService } from './features/plan-catalog/plan-catalog.service.js';
import { createUpdatesRepository } from './features/plan-catalog/updates/updates.repository.js';
import { registerProgramUpdatesRoutes } from './features/plan-catalog/updates/updates.routes.js';
import { startRun } from './features/program-runs/program-runs.service.js';
import type { ProgramsRepository } from './features/programs/programs.repository.js';
import { registerProgramsRoutes } from './features/programs/programs.routes.js';
import { createProgramsService } from './features/programs/programs.service.js';
import { registerProgramWritesRoutes } from './features/programs/programs.write.routes.js';
import { createProgramWritesService } from './features/programs/programs.write.service.js';
import { createRoutineFoldersRepository } from './features/routine-folders/routine-folders.repository.js';
import { registerRoutineFoldersRoutes } from './features/routine-folders/routine-folders.routes.js';
import { createRoutineFoldersService } from './features/routine-folders/routine-folders.service.js';
import { registerRoutineOrderRoutes } from './features/routine-folders/routine-order.routes.js';
import { createRoutineOrderService } from './features/routine-folders/routine-order.service.js';
import type { RoutinesRepository } from './features/routines/routines.repository.js';
import { registerRoutinesRoutes } from './features/routines/routines.routes.js';
import { createRoutinesService } from './features/routines/routines.service.js';
import { registerRoutineWritesRoutes } from './features/routines/routines.write.routes.js';
import { createRoutineWritesService } from './features/routines/routines.write.service.js';

/** The part of the composition root for plans themselves: routines, programs and ready-made ones. */

/** The lifter's routines and programs, read and written, and the folders they are kept in. */
export function createPlanServices(
  context: WriteContext,
  routines: RoutinesRepository,
  programs: ProgramsRepository,
) {
  const { scope, planLoads } = context;
  const folders = createRoutineFoldersRepository();
  return {
    routines: createRoutinesService(scope, routines, planLoads),
    programs: createProgramsService(scope, programs, planLoads),
    routineWrites: createRoutineWritesService({
      ...context,
      repository: routines,
      folderExists: async (trx, id) => (await folders.get(trx, id)) !== null,
    }),
    programWrites: createProgramWritesService({ ...context, repository: programs }),
    routineFolders: createRoutineFoldersService({ ...context, repository: folders }),
    routineOrder: createRoutineOrderService({
      ...context,
      repository: folders,
      routines: (trx) => routines.list(trx),
    }),
  };
}

/** The ready-made plans, those marked `owner` for the accounts the configuration names. */
export const createCatalogService = (
  config: Config,
  options: ServiceOptions,
  context: WriteContext,
) =>
  createPlanCatalogService({
    ...context,
    repository: createPlanCatalogRepository(),
    updates: createUpdatesRepository(),
    catalog: options.planCatalog,
    ownerUserIds: config.planCatalog.ownerUserIds,
    libraryExercise: options.library.get,
    startProgram: async (trx, userId, programId) => {
      await startRun(context, trx, userId, { program_id: programId });
    },
  });

export function registerPlans(
  app: FastifyInstance,
  services: ReturnType<typeof createPlanServices> & {
    planCatalog: ReturnType<typeof createCatalogService>;
  },
): void {
  registerRoutinesRoutes(app, services.routines);
  registerRoutineWritesRoutes(app, services.routineWrites);
  registerRoutineFoldersRoutes(app, services.routineFolders);
  registerRoutineOrderRoutes(app, services.routineOrder);
  registerPlanCatalogRoutes(app, services.planCatalog);
  registerProgramUpdatesRoutes(app, services.planCatalog.updates);
  registerProgramsRoutes(app, services.programs);
  registerProgramWritesRoutes(app, services.programWrites);
}
