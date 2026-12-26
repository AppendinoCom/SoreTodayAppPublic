import type { FastifyInstance } from 'fastify';
import { kindsIn, type WriteContext } from './composition.shared.js';
import { createBodyMeasurementsRepository } from './features/body-measurements/body-measurements.repository.js';
import { registerBodyMeasurementsRoutes } from './features/body-measurements/body-measurements.routes.js';
import { createBodyMeasurementsService } from './features/body-measurements/body-measurements.service.js';
import { createBodyWeightsRepository } from './features/body-weights/body-weights.repository.js';
import { registerBodyWeightsRoutes } from './features/body-weights/body-weights.routes.js';
import { createBodyWeightsService } from './features/body-weights/body-weights.service.js';
import type { ExerciseCatalog } from './features/exercises/exercise-catalog.service.js';
import { createGettingStartedRepository } from './features/getting-started/getting-started.repository.js';
import { registerGettingStartedRoutes } from './features/getting-started/getting-started.routes.js';
import { createGettingStartedService } from './features/getting-started/getting-started.service.js';
import { createGymWritesService } from './features/gyms/gym-writes.service.js';
import { createGymsRepository } from './features/gyms/gyms.repository.js';
import { registerGymsRoutes } from './features/gyms/gyms.routes.js';
import { createGymsService } from './features/gyms/gyms.service.js';
import { registerReadinessRoutes } from './features/readiness/readiness.routes.js';
import type { ReadinessService } from './features/readiness/readiness.service.js';
import { createSettingsRepository } from './features/settings/settings.repository.js';
import { registerSettingsRoutes } from './features/settings/settings.routes.js';
import { createSettingsService } from './features/settings/settings.service.js';
import { createTrainingProfileRepository } from './features/training-profile/training-profile.repository.js';
import { registerTrainingProfileRoutes } from './features/training-profile/training-profile.routes.js';
import { createTrainingProfileService } from './features/training-profile/training-profile.service.js';
import { createCheckInService } from './features/wellness/check-in.service.js';
import { createWellnessRepository } from './features/wellness/wellness.repository.js';
import { registerWellnessRoutes } from './features/wellness/wellness.routes.js';
import { createWellnessService } from './features/wellness/wellness.service.js';

/** The part of the composition root for the lifter: body, wellness, gyms and settings. */

/** The lifter: the body, wellness, the gyms, the settings and what the first steps ask. */
export function createLifterServices(context: WriteContext, catalog: ExerciseCatalog) {
  const { scope, writer, now } = context;
  const wellness = createWellnessService({
    scope,
    repository: createWellnessRepository(),
    kinds: kindsIn(catalog),
    now,
  });
  return {
    wellness,
    checkIns: createCheckInService({ scope, writer, now, days: wellness.days }),
    settings: createSettingsService({
      scope,
      writer,
      repository: createSettingsRepository(),
      now,
    }),
    gyms: createGymsService({
      ...{ scope, now, exercises: catalog.all },
      repository: createGymsRepository(),
    }),
    gymWrites: createGymWritesService({ ...context, repository: createGymsRepository() }),
    bodyWeights: createBodyWeightsService({
      ...context,
      repository: createBodyWeightsRepository(),
    }),
    bodyMeasurements: createBodyMeasurementsService({
      ...context,
      repository: createBodyMeasurementsRepository(),
    }),
    trainingProfile: createTrainingProfileService({
      ...context,
      repository: createTrainingProfileRepository(),
    }),
    gettingStarted: createGettingStartedService({
      scope,
      repository: createGettingStartedRepository(),
    }),
  };
}

export function registerLifter(
  app: FastifyInstance,
  services: ReturnType<typeof createLifterServices> & {
    readiness: ReadinessService;
    now: () => Date;
  },
): void {
  registerBodyWeightsRoutes(app, services.bodyWeights);
  registerTrainingProfileRoutes(app, services.trainingProfile);
  registerGettingStartedRoutes(app, services.gettingStarted);
  registerBodyMeasurementsRoutes(app, services.bodyMeasurements);
  registerWellnessRoutes(app, services.wellness, services.checkIns, services.now);
  registerReadinessRoutes(app, services.readiness);
  registerSettingsRoutes(app, services.settings);
  registerGymsRoutes(app, services.gyms, services.gymWrites);
}
