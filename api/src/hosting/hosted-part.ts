import type { FastifyInstance } from 'fastify';
import type { Config } from '../config.js';
import type { Database } from '../db/database.js';
import type { UserScope, UserTransaction } from '../db/user-scope.js';
import type { CapabilityProvider } from '../features/capabilities/capabilities.js';
import type { VerifiedApp } from '../features/oauth/verified-app.js';
import type { WeekPlannerDeps } from '../features/week-planner/week-facts.js';
import type { LimitedAppVerifier } from '../plugins/auth.js';

/**
 * The seam between this server and what only its hosted instance has. The server knows this type
 * and the one file that fills it, `src/hosted/index.ts`; what is behind that file it never names.
 * In a copy without the hosted part the file is there too and fills it with nothing.
 */
export interface HostedPart {
  /** An app the owner of this server has checked, which signs in with a client of its own. */
  verifiedApp: VerifiedApp | null;
  /** Reads the tokens of that app, which open only the routes registered here. */
  limitedApps: LimitedAppVerifier | null;
  /** Decides what each account may do under `ENTITLEMENTS_MODE=managed`; null: it cannot. */
  capabilities: CapabilityProvider | null;
  /** Routes of its own. They stay out of the OpenAPI document (`schema: { hide: true }`). */
  registerRoutes(app: FastifyInstance): void;
  /** Deletes what it keeps about an account, in the transaction that deletes the rest. */
  deleteAccount(trx: UserTransaction, userId: string): Promise<number>;
}

/** What the server gives the hosted part to build on. */
export interface HostedContext {
  /** Its variables are in `config.env`: it reads them itself and throws when they are wrong. */
  config: Config;
  db: Database;
  scope: UserScope;
  now: () => Date;
  newId: () => string;
  /** Writes a warning to the server's log. */
  warn: (context: object, message: string) => void;
  /** The lifter's plan, their log and their exercises, as the week planner reads them. */
  week: WeekPlannerDeps;
}

export type CreateHostedPart = (context: HostedContext) => HostedPart;
