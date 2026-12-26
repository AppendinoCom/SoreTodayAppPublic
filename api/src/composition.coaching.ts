import type { FastifyInstance } from 'fastify';
import type { Config } from './config.js';
import type { Database } from './db/database.js';
import type { UserScope } from './db/user-scope.js';
import type { ScheduleServices } from './composition.schedule.js';
import { registerCoachAssignRoutes } from './features/coach-assign/coach-assign.js';
import { registerCoachNotesRoutes } from './features/coach-notes/coach-notes.routes.js';
import { createCoachNotesService } from './features/coach-notes/coach-notes.service.js';
import { createCoachOverviewRepository } from './features/coach-overview/coach-overview.repository.js';
import { registerCoachOverviewRoutes } from './features/coach-overview/coach-overview.routes.js';
import { createCoachOverviewService } from './features/coach-overview/coach-overview.service.js';
import { createCoachingRepository } from './features/coaching/coaching.repository.js';
import { registerCoachingRoutes } from './features/coaching/coaching.routes.js';
import {
  createCoachingService,
  type CoachingService,
} from './features/coaching/coaching.service.js';
import { registerDayNotesRoutes } from './features/day-notes/day-notes.routes.js';
import { overviewRunOf } from './features/plan/overview-run.js';
import { registerRunDaysRoutes } from './features/plan/run-days.routes.js';
import { registerProgramRunsRoutes } from './features/program-runs/program-runs.routes.js';
import type { createPlanImportsService } from './features/sharing/plan-imports.service.js';
import { createSyncRepository } from './features/sync/sync.repository.js';
import { createSyncService, type SyncService } from './features/sync/sync.service.js';

/** The part of the composition root for sync, which asks coaching first, and for what a coach does. */

/** The synced setting behind "I'm a coach" (docs/adr/0005-coach-features.md). */
export const COACH_MODE_SETTING = 'coaching.coachMode';

/** Coaching first: sync asks it whether a coach manages the lifter's plans. */
export function createSyncAndCoaching(
  config: Config,
  db: Database,
  scope: UserScope,
  now: () => Date,
  newId: () => string,
) {
  const coaching = createCoachingService({
    repository: createCoachingRepository(db),
    now,
    newId,
    webUrl: config.webUrl,
    coachModeSetting: (userId) =>
      scope(userId, async (trx) => {
        const row = await trx
          .selectFrom('settings')
          .select('value')
          .where('id', '=', COACH_MODE_SETTING)
          .where('deleted_at', 'is', null)
          .executeTakeFirst();
        return row?.value === true;
      }),
  });
  const sync = createSyncService({
    scope,
    repository: createSyncRepository(),
    pushMaxRows: config.sync.pushMaxRows,
    pullMaxRows: config.sync.pullMaxRows,
    now,
    isManaged: coaching.isManagedByCoach,
  }) satisfies SyncService;
  return { coaching, sync };
}

interface CoachServiceDeps {
  db: Database;
  scope: UserScope;
  now: () => Date;
  newId: () => string;
  coaching: CoachingService;
  schedule: ScheduleServices;
}

/** What a coach reads about clients: the overview, a client's calendar, private notes. */
export function createCoachServices({
  db,
  scope,
  now,
  newId,
  coaching,
  schedule,
}: CoachServiceDeps) {
  const activeClients = async (coachId: string) =>
    (await coaching.relationships(coachId, { role: 'coach', status: 'active' })).map((link) => ({
      ...link.client,
      relationship_id: link.id,
      since: link.accepted_at ?? link.created_at,
    }));
  return {
    coachOverview: createCoachOverviewService({
      scope,
      repository: createCoachOverviewRepository(),
      now,
      activeClients,
      plannedBetween: (clientId, from, to) => schedule.plannedSessions.between(clientId, from, to),
      notesBetween: (clientId, from, to) => schedule.dayNotes.between(clientId, from, to),
      recordEvents: (coachId, events) => coaching.recordClientEvents(coachId, events),
      runOf: overviewRunOf,
    }),
    coachNotes: createCoachNotesService({ db, now, newId, isCoachOf: coaching.isActiveCoachOf }),
  };
}

/** What a coach does for clients: day notes, the overview, private notes, runs and giving plans. */
export function registerCoachRoutes(
  app: FastifyInstance,
  services: ReturnType<typeof createCoachServices> &
    ScheduleServices & {
      coaching: CoachingService;
      planImports: ReturnType<typeof createPlanImportsService>;
    },
): void {
  registerDayNotesRoutes(app, {
    service: services.dayNotes,
    authorOf: async (actorId) => ({
      id: actorId,
      name: (await services.coaching.profile(actorId)).display_name,
    }),
  });
  registerCoachingRoutes(app, services.coaching, (userId) =>
    services.coachOverview.refreshNotifications(userId),
  );
  registerCoachOverviewRoutes(app, services.coachOverview);
  registerProgramRunsRoutes(app, services.programRuns);
  registerRunDaysRoutes(app, services.runDays);
  registerCoachAssignRoutes(app, {
    isCoachOf: services.coaching.isActiveCoachOf,
    planFile: (userId, query) => services.planImports.planFile(userId, query),
    importPlan: (userId, plan) => services.planImports.importPlan(userId, plan),
  });
  registerCoachNotesRoutes(app, services.coachNotes);
}
