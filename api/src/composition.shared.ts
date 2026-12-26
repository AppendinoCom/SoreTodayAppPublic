import type { PlanLoadsReader } from './db/plan-loads.js';
import type { RowWriter } from './db/row-writer.js';
import type { UserScope, UserTransaction } from './db/user-scope.js';
import type { ExerciseKind } from './engine/cardio/log.js';
import type { ExerciseLibrary } from './library/exercise-library.js';
import type { PlanCatalog } from './library/plan-catalog.js';
import type { AuthAdmin } from './features/account/auth-admin.js';
import type { AppleId } from './features/apple-sign-in/apple-id.js';
import type { CapabilityProvider } from './features/capabilities/capabilities.js';
import type { ExerciseCatalog } from './features/exercises/exercise-catalog.service.js';
import type { OneTimeCodes } from './features/review-sign-in/one-time-codes.js';
import type { MailSender } from './features/sign-in-mail/graph-mail.js';
import type { CreateHostedPart } from './hosting/hosted-part.js';
import { createSettingsRepository } from './features/settings/settings.repository.js';

/** What the parts of the composition root share. */

export interface ServiceOptions {
  library: ExerciseLibrary;
  planCatalog: PlanCatalog;
  /** Clock of the services. */
  now?: (() => Date) | undefined;
  /** Ids of rows the server makes. */
  newId?: (() => string) | undefined;
  authAdmin?: AuthAdmin | undefined;
  /** Apple's side of Sign in with Apple; Apple itself by default, with a key. */
  appleId?: AppleId | undefined;
  /** Writes a warning to the server's log. */
  warn: (context: object, message: string) => void;
  /** Mails the sign-in codes; Microsoft Graph by default. */
  sendMail?: MailSender | undefined;
  /** Makes the review account's one-time codes; Supabase by default, with a service-role key. */
  oneTimeCodes?: OneTimeCodes | undefined;
  /** What accounts may do; by default the provider of `ENTITLEMENTS_MODE`. */
  capabilities?: CapabilityProvider | undefined;
  /** Slugs of public links; random by default. */
  newSlug?: (() => string) | undefined;
  /** What only the hosted server has; that of src/hosted by default. */
  hostedPart?: CreateHostedPart | undefined;
}

/** What every service that writes is given. */
export interface WriteContext {
  scope: UserScope;
  writer: RowWriter;
  planLoads: PlanLoadsReader;
  now: () => Date;
  newId: () => string;
  /** Whether a coach manages the lifter's plans. */
  isManaged: (userId: string) => Promise<boolean>;
}

/** Exercises as the statistics and the planner know them, the lifter's over the library's. */
export const exerciseInfos =
  (catalog: ExerciseCatalog) => async (trx: UserTransaction, ids: readonly string[]) =>
    new Map(
      [...(await catalog.facts(trx, ids))].map(([id, entry]) => [
        id,
        {
          name: entry.name,
          primaryMuscles: entry.primary_muscles,
          secondaryMuscles: entry.secondary_muscles,
          libraryId: entry.library_id,
          inputMode: entry.input_mode,
        },
      ]),
    );

/** Every setting the lifter has, by its key. */
export const settingsByKey = async (trx: UserTransaction): Promise<ReadonlyMap<string, unknown>> =>
  new Map((await createSettingsRepository().list(trx)).map((row) => [row.id, row.data.value]));

/** What tells which activity an exercise is, by its id; one nobody knows is left out. */
export const kindsIn =
  (catalog: ExerciseCatalog) =>
  async (trx: UserTransaction, ids: readonly string[]): Promise<Map<string, ExerciseKind>> =>
    new Map(
      [...(await catalog.facts(trx, ids))].map(([id, entry]) => [
        id,
        { name: entry.name, libraryId: entry.library_id, inputMode: entry.input_mode },
      ]),
    );
