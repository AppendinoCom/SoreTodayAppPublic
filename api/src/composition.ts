import { randomUUID } from 'node:crypto';
import type { FastifyInstance } from 'fastify';
import { sql } from 'kysely';
import type { Config } from './config.js';
import type { Database } from './db/database.js';
import { createUserScope } from './db/user-scope.js';
import { createAccountServices, registerAccount } from './composition.account.js';
import {
  createCoachServices,
  createSyncAndCoaching,
  registerCoachRoutes,
} from './composition.coaching.js';
import { createDataServices, registerData } from './composition.data.js';
import { createLifterServices, registerLifter } from './composition.lifter.js';
import { createPlanCheck } from './composition.plan-check.js';
import { createCatalogService, createPlanServices, registerPlans } from './composition.plans.js';
import {
  createCardioServices,
  createPlanReads,
  createPlanners,
  createScheduleServices,
  registerSchedule,
  weekPlannerDeps,
} from './composition.schedule.js';
import type { ServiceOptions } from './composition.shared.js';
import { createSharingServices, registerSharing } from './composition.sharing.js';
import { createStatsServices, registerStatistics } from './composition.stats.js';
import {
  createExerciseServices,
  createWorkoutServices,
  registerExercises,
  registerWorkouts,
} from './composition.workouts.js';
import { registerAccessRoutes } from './features/auth/access.routes.js';
import { createCapabilityProvider } from './features/capabilities/capabilities.js';
import { registerCapabilitiesRoutes } from './features/capabilities/capabilities.routes.js';
import { createExerciseCatalog } from './features/exercises/exercise-catalog.service.js';
import { createExercisesRepository } from './features/exercises/exercises.repository.js';
import { registerHealthRoutes } from './features/health/health.routes.js';
import { registerInstanceRoutes } from './features/instance/instance.routes.js';
import { createProgramsRepository } from './features/programs/programs.repository.js';
import { createRoutinesRepository } from './features/routines/routines.repository.js';
import { registerSyncRoutes } from './features/sync/sync.routes.js';
import { createWorkoutsRepository } from './features/workouts/workouts.repository.js';
import { createHostedPart } from './hosted/index.js';

/**
 * The service layer, built once. The HTTP routes call these, for the app (Supabase session) and
 * the public API and MCP server (API keys) alike; none of them talks to the database itself.
 * Every write goes through the sync rules (`sync.writeRows`), so REST and MCP writes reach the
 * lifter's devices like the writes of any other device.
 */
export function createServices(config: Config, db: Database, options: ServiceOptions) {
  const { library } = options;
  const scope = createUserScope(db);
  const now = options.now ?? (() => new Date());
  const newId = options.newId ?? randomUUID;
  const { coaching, sync } = createSyncAndCoaching(config, db, scope, now, newId);
  const exercises = createExercisesRepository();
  const catalog = createExerciseCatalog(exercises, library);
  const repositories = {
    routines: createRoutinesRepository(),
    programs: createProgramsRepository(),
  };
  const { routines, programs } = repositories;
  const { plan, planLoads, repLoads } = createPlanReads(scope, catalog, now);
  const isManaged = coaching.isManagedByCoach;
  const context = { scope, writer: sync.writeRows, now, newId, isManaged, planLoads };
  const schedule = createScheduleServices(context);
  const plans = createPlanServices(context, routines, programs);
  const reads = createWorkoutsRepository();
  const workouts = createWorkoutServices(context, reads, routines, plan, catalog);
  const week = weekPlannerDeps(context, catalog);
  const seam = { config, db, scope, now, newId, week, warn: options.warn };
  const hosted = (options.hostedPart ?? createHostedPart)(seam);
  return {
    ...{ now, sync, coaching, plan, repLoads, hosted, ...schedule, ...plans, ...workouts },
    capabilities:
      options.capabilities ??
      createCapabilityProvider(config.entitlementsMode, hosted.capabilities),
    planCatalog: createCatalogService(config, options, context),
    planCheck: createPlanCheck({ scope, now, catalog, ...repositories }),
    ...createSharingServices({ config, db, options, ...context, catalog }),
    ...createCoachServices({ db, scope, now, newId, coaching, schedule }),
    ...createCardioServices(context, plan, catalog, schedule.plannedSessions),
    ...createPlanners(context, catalog, plan, { ...plans, ...workouts }),
    ...createDataServices({ ...context, library, catalog }, sync.eraseDeleted),
    ...createExerciseServices(context, exercises, catalog, library),
    ...createStatsServices(context, catalog, schedule.plannedSessions, routines),
    ...createLifterServices(context, catalog),
    ...createAccountServices({
      ...{ config, db, scope, now, newId },
      ...{ authAdmin: options.authAdmin, sendMail: options.sendMail },
      ...{ appleId: options.appleId, warn: options.warn, oneTimeCodes: options.oneTimeCodes },
      ...{ purgeCoaching: (userId) => coaching.purgeUser(userId), hosted },
    }),
  };
}

export type Services = ReturnType<typeof createServices>;

export function registerRoutes(
  app: FastifyInstance,
  db: Database,
  services: Services,
  config: Config,
): void {
  const { commit } = config;
  registerHealthRoutes(
    app,
    async () => {
      try {
        await sql`select 1`.execute(db);
        return true;
      } catch {
        return false;
      }
    },
    { commit },
  );
  registerSyncRoutes(app, services.sync);
  registerWorkouts(app, services);
  registerPlans(app, services);
  registerExercises(app, services);
  registerStatistics(app, services);
  registerSchedule(app, services);
  registerLifter(app, services);
  registerData(app, services);
  registerAccount(app, services, config);
  registerAccessRoutes(app);
  registerCoachRoutes(app, services);
  registerCapabilitiesRoutes(app, services.capabilities);
  registerSharing(app, services, config);
  services.hosted.registerRoutes(app);
  registerInstanceRoutes(app, {
    ...config.instance,
    commit,
    authUrl: config.supabaseUrl,
    providers: config.instance.authProviders,
    webUrl: config.webUrl,
    mcpSignIn: config.oauth !== null,
    entitlementsMode: services.capabilities.mode,
  });
}
