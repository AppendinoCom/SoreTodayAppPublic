import type { FastifyInstance } from 'fastify';
import type { Config } from './config.js';
import type { Database } from './db/database.js';
import type { RowWriter } from './db/row-writer.js';
import type { UserScope } from './db/user-scope.js';
import type { ServiceOptions } from './composition.shared.js';
import type { ExerciseCatalog } from './features/exercises/exercise-catalog.service.js';
import { registerPlanImportsRoutes } from './features/sharing/plan-imports.routes.js';
import { createPlanImportsService } from './features/sharing/plan-imports.service.js';
import { newSlug } from './features/sharing/share-slug.js';
import { createPublicSharesService } from './features/sharing/shares.public.js';
import { registerPublicSharesRoutes } from './features/sharing/shares.public.routes.js';
import { createSharesRepository } from './features/sharing/shares.repository.js';
import { registerSharesRoutes } from './features/sharing/shares.routes.js';
import { createSharesService } from './features/sharing/shares.service.js';

/** The part of the composition root for plans given out by a link and taken in. */

interface SharingDeps {
  config: Config;
  db: Database;
  options: ServiceOptions;
  scope: UserScope;
  writer: RowWriter;
  now: () => Date;
  newId: () => string;
  catalog: ExerciseCatalog;
}

/** Public links of plans and taking plans in (ADR 0004). */
export function createSharingServices(deps: SharingDeps) {
  const repository = createSharesRepository();
  const webUrl = deps.config.webUrl;
  const publicShares = createPublicSharesService({
    db: deps.db,
    repository,
    library: deps.options.library,
    webUrl,
  });
  return {
    shares: createSharesService({
      scope: deps.scope,
      repository,
      displayName: async (trx, userId) =>
        (
          await trx
            .selectFrom('member_profiles')
            .select('display_name')
            .where('user_id', '=', userId)
            .executeTakeFirst()
        )?.display_name ?? null,
      primaryMuscles: async (trx, ids) => {
        const facts = await deps.catalog.facts(trx, ids);
        return new Map([...facts].map(([id, entry]) => [id, entry.primary_muscles]));
      },
      now: deps.now,
      newId: deps.newId,
      newSlug: deps.options.newSlug ?? newSlug,
      webUrl,
    }),
    publicShares,
    planImports: createPlanImportsService({
      scope: deps.scope,
      writer: deps.writer,
      repository,
      publicShares,
      now: deps.now,
    }),
  };
}

export function registerSharing(
  app: FastifyInstance,
  services: ReturnType<typeof createSharingServices>,
  config: Config,
): void {
  registerSharesRoutes(app, services.shares);
  registerPublicSharesRoutes(app, services.publicShares, {
    perMinute: config.rateLimit.publicPerMinute,
  });
  registerPlanImportsRoutes(app, services.planImports);
}
