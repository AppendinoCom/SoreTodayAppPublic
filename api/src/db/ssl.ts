import { readFileSync } from 'node:fs';
import type { PoolConfig } from 'pg';

/**
 * How the database connection is secured.
 * - `default`: the URL decides (local Supabase has no TLS).
 * - `verify`: TLS with the certificate chain and host name verified against a custom root CA (Supabase pooler).
 * - `insecure`: TLS without verification; an explicit escape hatch, never a default.
 */
export interface DatabaseSsl {
  mode: 'default' | 'verify' | 'insecure';
  /** PEM content of the root CA (verify mode). */
  caCert?: string | undefined;
  /** Path of a PEM file with the root CA (verify mode), used when `caCert` is not set. */
  caCertPath?: string | undefined;
}

/** URL parameters that node-postgres turns into an `ssl` object which would override ours. */
const SSL_URL_PARAMS = [
  'ssl',
  'sslmode',
  'sslrootcert',
  'sslcert',
  'sslkey',
  'sslnegotiation',
  'uselibpqcompat',
];

/**
 * node-postgres merges the parsed connection string over the config, so `?sslmode=...` in the URL would silently replace
 * our `ssl` object (`sslmode=no-verify` would turn verification off). The SSL parameters are therefore removed.
 */
export function stripSslParams(databaseUrl: string): string {
  const url = new URL(databaseUrl);
  for (const name of SSL_URL_PARAMS) url.searchParams.delete(name);
  return url.toString();
}

/** Env vars cannot always hold newlines; accept PEM written with literal `\n` sequences too. */
export function normalizePem(pem: string): string {
  const text = pem.includes('\n') ? pem : pem.replace(/\\n/g, '\n');
  return text.trim();
}

export type ReadTextFile = (path: string) => string;

/** Pool connection options (connection string + TLS) for the given security mode. */
export function buildPoolConnection(
  databaseUrl: string,
  ssl: DatabaseSsl,
  readTextFile: ReadTextFile = (path) => readFileSync(path, 'utf8'),
): Pick<PoolConfig, 'connectionString' | 'ssl'> {
  if (ssl.mode === 'default') return { connectionString: databaseUrl };
  const connectionString = stripSslParams(databaseUrl);
  if (ssl.mode === 'insecure') {
    return { connectionString, ssl: { rejectUnauthorized: false } };
  }
  const pem = ssl.caCert ?? (ssl.caCertPath ? readTextFile(ssl.caCertPath) : undefined);
  if (pem === undefined || pem.trim() === '') {
    throw new Error('DATABASE_CA_CERT or DATABASE_CA_CERT_PATH must contain a PEM certificate');
  }
  return { connectionString, ssl: { ca: normalizePem(pem), rejectUnauthorized: true } };
}
