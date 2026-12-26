import { readdir, readFile } from 'node:fs/promises';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { PGlite } from '@electric-sql/pglite';
import { PGLiteSocketServer } from '@electric-sql/pglite-socket';

const here = dirname(fileURLToPath(import.meta.url));
export const MIGRATIONS_DIR = resolve(here, '../../../db/supabase/migrations');

/** A Postgres running inside this process, with the Supabase shim and every migration applied. */
export interface LocalPostgres {
  /** Connection string for `pg`; one client at a time. */
  url: string;
  /** Runs SQL as the superuser, outside the API (test setup). */
  exec(sql: string): Promise<void>;
  stop(): Promise<void>;
}

async function migrations(): Promise<string[]> {
  const names = (await readdir(MIGRATIONS_DIR)).filter((name) => name.endsWith('.sql')).sort();
  return Promise.all(names.map((name) => readFile(join(MIGRATIONS_DIR, name), 'utf8')));
}

/**
 * Starts PGlite (Postgres compiled to WebAssembly, nothing to install) behind a socket, so the API
 * talks to it through the same `pg` driver as to Supabase.
 *
 * PGlite is one database session: every connection shares it, transactions included. The API uses
 * one connection (pool size 1) against it; `maxConnections` above 1 is only for tools that read
 * without transactions, like the type generator.
 */
export async function startLocalPostgres(maxConnections = 1): Promise<LocalPostgres> {
  const db = await PGlite.create();
  await db.exec(await readFile(join(here, 'supabase-shim.sql'), 'utf8'));
  for (const migration of await migrations()) await db.exec(migration);
  const server = new PGLiteSocketServer({ db, port: 0, host: '127.0.0.1', maxConnections });
  await server.start();
  const address = server.getServerConn();
  return {
    url: `postgresql://postgres:postgres@${address}/postgres`,
    exec: async (sql) => {
      await db.exec(sql);
    },
    stop: async () => {
      await server.stop();
      await db.close();
    },
  };
}
