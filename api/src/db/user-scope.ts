import { AsyncLocalStorage } from 'node:async_hooks';
import { sql, type Transaction } from 'kysely';
import type { Database } from './database.js';
import type { DB } from './generated/database.js';

/** A transaction in which the database itself lets the user reach only their own rows. */
export type UserTransaction = Transaction<DB>;

/** Runs work against a user's rows; the repositories receive it from the services. */
export type UserScope = <T>(
  userId: string,
  work: (trx: UserTransaction) => Promise<T>,
) => Promise<T>;

interface ActorContext {
  actorId: string | null;
}

/**
 * The signed-in actor of the current request. A coach acting for a client passes the client's id
 * as `userId` to the services, while this context says who is really signed in; the database then
 * receives `act_as` in the claims and `app.row_owner()` accepts it only for an active link.
 */
const actorContext = new AsyncLocalStorage<ActorContext>();

/**
 * Opens an empty actor context for one request and continues the request inside it. It must wrap
 * the rest of the request (a callback-style `onRequest` hook calling `next`): a store entered later
 * inside an async hook does not reach the route handler.
 */
export function withActorContext(next: () => void): void {
  actorContext.run({ actorId: null }, next);
}

/**
 * Records the signed-in actor in the request's context from {@link withActorContext}; outside one
 * (a script or a test) it sets the actor for the rest of the current async execution.
 */
export function enterActorContext(actorId: string): void {
  const store = actorContext.getStore();
  if (store === undefined) actorContext.enterWith({ actorId });
  else store.actorId = actorId;
}

/**
 * Runs `work` in one transaction as the role `authenticated` with the user's id where Supabase puts
 * it (`request.jwt.claims`), so the row-level security policies of db/ apply to every query, as
 * they would for a client of the Supabase Data API. A forgotten `where user_id = …` then returns
 * nothing of anyone else's instead of leaking it. When a coach acts for a client, `sub` stays the
 * coach and `act_as` names the client; the owner policies resolve that through `app.row_owner()`.
 * Both settings end with the transaction.
 */
export function createUserScope(db: Database): UserScope {
  return (userId, work) =>
    db.transaction().execute(async (trx) => {
      const actorId = actorContext.getStore()?.actorId ?? userId;
      const claims = JSON.stringify(
        actorId === userId
          ? { sub: actorId, role: 'authenticated' }
          : { sub: actorId, role: 'authenticated', act_as: userId },
      );
      await sql`select set_config('role', 'authenticated', true), set_config('request.jwt.claims', ${claims}, true)`.execute(
        trx,
      );
      return work(trx);
    });
}
