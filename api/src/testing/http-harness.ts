import { randomUUID } from 'node:crypto';
import type { FastifyInstance, LightMyRequestResponse } from 'fastify';
import { buildApp, type AppDependencies } from '../app.js';
import type { Config } from '../config.js';
import { createDatabase, type Database } from '../db/database.js';
import { startLocalPostgres, type LocalPostgres } from './postgres-harness.js';
import { createTestConfig } from './test-config.js';
import { signTestToken, TEST_JWT_SECRET } from './tokens.js';

type Method = 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';

/** The API over a fresh in-process Postgres with every migration, and lifters to call it as. */
export interface TestApi {
  app: FastifyInstance;
  db: Database;
  postgres: LocalPostgres;
  /** Creates a lifter (an auth user) and returns their id. */
  newUser(): Promise<string>;
  call(
    userId: string,
    method: Method,
    url: string,
    body?: unknown,
  ): Promise<LightMyRequestResponse>;
  anonymous(method: Method, url: string): Promise<LightMyRequestResponse>;
  /** Calls with an API key (or any other bearer token) instead of a session. */
  withKey(
    key: string,
    method: Method,
    url: string,
    body?: unknown,
  ): Promise<LightMyRequestResponse>;
  close(): Promise<void>;
}

export interface TestApiOptions {
  config?: Partial<Config>;
  now?: () => Date;
  dependencies?: Omit<AppDependencies, 'db' | 'now'>;
  /** What makes the app; the API alone by default. */
  build?: typeof buildApp;
}

/** A clock that moves on a millisecond each time it is read, so every write is later than the last. */
export function tickingClock(start = '2026-12-06T08:00:00Z'): () => Date {
  let at = new Date(start).getTime();
  return () => new Date(at++);
}

export async function startTestApi(options: TestApiOptions = {}): Promise<TestApi> {
  const postgres = await startLocalPostgres();
  // PGlite is one session: one connection, so transactions never interleave.
  const db = createDatabase(postgres.url, { mode: 'default' }, 1);
  const config = createTestConfig({ jwtSecret: TEST_JWT_SECRET, ...options.config });
  const app = await (options.build ?? buildApp)(config, {
    db,
    ...options.dependencies,
    ...(options.now && { now: options.now }),
  });
  return {
    app,
    db,
    postgres,
    async newUser() {
      const id = randomUUID();
      await postgres.exec(
        `insert into auth.users (id, email) values ('${id}', '${id}@example.com')`,
      );
      return id;
    },
    async call(userId, method, url, body) {
      const token = await signTestToken({ sub: userId });
      return app.inject({
        method,
        url,
        headers: { authorization: `Bearer ${token}` },
        ...(body === undefined ? {} : { payload: body as object }),
      });
    },
    anonymous: (method, url) => app.inject({ method, url }),
    withKey: (key, method, url, body) =>
      app.inject({
        method,
        url,
        headers: { authorization: `Bearer ${key}` },
        ...(body === undefined ? {} : { payload: body as object }),
      }),
    async close() {
      await app.close();
      await db.destroy();
      await postgres.stop();
    },
  };
}
