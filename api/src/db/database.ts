import { Kysely, PostgresDialect } from 'kysely';
import pg from 'pg';
import { parseInstant } from '../engine/sync/instant.js';
import type { DB } from './generated/database.js';
import { buildPoolConnection, type DatabaseSsl } from './ssl.js';

export type Database = Kysely<DB>;

const TIMESTAMPTZ = 1184;
const INT8 = 20;
const DATE = 1082;

/**
 * Moments stay text in the API's one shape (a Date would drop microseconds), days stay text, change
 * numbers fit a JavaScript number.
 */
const types = {
  getTypeParser: ((oid: number, format?: 'text' | 'binary') => {
    if (oid === TIMESTAMPTZ) return (value: string) => parseInstant(value) ?? value;
    if (oid === INT8) return (value: string) => Number(value);
    // A calendar day stays `2026-12-05`; a Date would move it by the server's time zone.
    if (oid === DATE) return (value: string) => value;
    return pg.types.getTypeParser(oid, format as 'text');
  }) as typeof pg.types.getTypeParser,
};

/**
 * Kysely over a pg pool. The pool connects lazily, so building the app (tests, OpenAPI generation)
 * never needs a running database. Tables live in schema `app`, hence the search path, set on every
 * new connection (poolers may drop startup parameters, so the Supabase pooler must run in session
 * mode, port 5432).
 */
export function createDatabase(
  databaseUrl: string,
  ssl: DatabaseSsl = { mode: 'default' },
  poolSize = 10,
): Database {
  const pool = new pg.Pool({ ...buildPoolConnection(databaseUrl, ssl), max: poolSize, types });
  pool.on('connect', (client) => {
    // A failure surfaces on the first real query of this connection; it must not crash the process.
    client.query('set search_path to app, public').catch(() => undefined);
  });
  return new Kysely<DB>({ dialect: new PostgresDialect({ pool }) });
}
