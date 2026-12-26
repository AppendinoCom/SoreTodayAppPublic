/**
 * Generates the Kysely types of the database (src/db/generated/database.ts) from the migrations.
 * Starts the in-process Postgres with every migration applied unless DATABASE_URL points at one
 * (e.g. local Supabase), so it needs nothing installed.
 */
import { spawn } from 'node:child_process';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { startLocalPostgres } from '../src/testing/postgres-harness.js';

const apiDir = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const local = process.env['DATABASE_URL'] ? null : await startLocalPostgres(10);
const url = process.env['DATABASE_URL'] ?? local?.url ?? '';

/** Runs a command without blocking this process, which serves the in-process database meanwhile. */
function run(command: string, args: string[]): Promise<void> {
  return new Promise((resolvePromise, reject) => {
    const child = spawn(command, args, { cwd: apiDir, stdio: 'inherit' });
    child.on('error', reject);
    child.on('exit', (code) =>
      code === 0 ? resolvePromise() : reject(new Error(`${command} exited with ${code}`)),
    );
  });
}

try {
  await run('kysely-codegen', [
    '--dialect',
    'postgres',
    '--url',
    url,
    '--default-schema',
    'app',
    '--include-pattern',
    'app.*',
    // The pool reads timestamptz and date as text (src/db/database.ts).
    '--type-mapping',
    '{"timestamptz":"string","date":"string"}',
    '--out-file',
    'src/db/generated/database.ts',
  ]);
} finally {
  await local?.stop();
}
