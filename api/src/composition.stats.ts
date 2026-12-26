import type { FastifyInstance } from 'fastify';
import type { ScheduleServices } from './composition.schedule.js';
import type { WriteContext } from './composition.shared.js';
import { createBodyMeasurementsRepository } from './features/body-measurements/body-measurements.repository.js';
import {
  createMeasurementTrend,
  registerMeasurementTrendRoute,
} from './features/body-measurements/measurement-trend.js';
import { createBodyWeightsRepository } from './features/body-weights/body-weights.repository.js';
import {
  createWeightTrend,
  registerWeightTrendRoute,
} from './features/body-weights/weight-trend.js';
import type { ExerciseCatalog } from './features/exercises/exercise-catalog.service.js';
import { createActiveGym } from './features/gyms/active-gym.js';
import { createGymsRepository } from './features/gyms/gyms.repository.js';
import { overviewRunOf } from './features/plan/overview-run.js';
import type { RoutinesRepository } from './features/routines/routines.repository.js';
import { registerPlanVolumeRoute } from './features/stats/plan-volume.routes.js';
import { registerProgressRoutes } from './features/stats/progress.routes.js';
import { createProgressService } from './features/stats/progress.service.js';
import { createStatsRepository } from './features/stats/stats.repository.js';
import { registerStatsRoutes } from './features/stats/stats.routes.js';
import { createStatsService } from './features/stats/stats.service.js';
import { createTrainingLogRepository } from './features/stats/training-log.repository.js';

/** The part of the composition root for what the log says over time. */

/** The statistics; those over a period also read the weekly plan and the active program run. */
export function createStatsServices(
  { scope, now }: WriteContext,
  catalog: ExerciseCatalog,
  plannedSessions: ScheduleServices['plannedSessions'],
  routines: RoutinesRepository,
) {
  const bodyWeights = createBodyWeightsRepository();
  const activeGym = createActiveGym(createGymsRepository(), now);
  return {
    weightTrend: createWeightTrend({ scope, repository: bodyWeights, now }),
    measurementTrend: createMeasurementTrend({
      scope,
      repository: createBodyMeasurementsRepository(),
      weighIns: bodyWeights.everyDay,
      now,
    }),
    stats: createStatsService(scope, createStatsRepository(), catalog.facts, now),
    progress: createProgressService({
      scope,
      repository: createTrainingLogRepository(),
      infos: catalog.facts,
      weighIns: bodyWeights.everyDay,
      plannedBetween: plannedSessions.between,
      lists: {
        infos: catalog.facts,
        weighIns: bodyWeights.everyDay,
        routines: async (trx) => (await routines.list(trx)).map(({ data }) => data.document),
        gymWeights: async (trx) => (await activeGym(trx))?.weights ?? null,
      },
      activeRun: (trx, today, calendar) => overviewRunOf(trx, today, calendar, today),
      now,
    }),
  };
}

/** What the log says over time: training, muscles, exercises, records, cardio and the body. */
export function registerStatistics(
  app: FastifyInstance,
  services: ReturnType<typeof createStatsServices>,
): void {
  registerStatsRoutes(app, services.stats);
  registerPlanVolumeRoute(app, services.stats);
  registerProgressRoutes(app, services.progress);
  registerWeightTrendRoute(app, services.weightTrend);
  registerMeasurementTrendRoute(app, services.measurementTrend);
}
