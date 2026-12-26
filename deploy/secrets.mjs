/* global Buffer */
import { createHmac, randomBytes } from 'node:crypto';
import { access, mkdir, rename, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';

const YEAR_SECONDS = 365 * 24 * 60 * 60;
const random = () => randomBytes(32).toString('hex');
const base64url = (value) => Buffer.from(JSON.stringify(value)).toString('base64url');

/** The key the API administers accounts with: a token of the role `service_role`, for ten years. */
export function serviceRoleKey(jwtSecret, now = new Date()) {
  const issuedAt = Math.floor(now.getTime() / 1000);
  const claims = { role: 'service_role', iat: issuedAt, exp: issuedAt + 10 * YEAR_SECONDS };
  const body = `${base64url({ alg: 'HS256', typ: 'JWT' })}.${base64url(claims)}`;
  return `${body}.${createHmac('sha256', jwtSecret).update(body).digest('base64url')}`;
}

/** Every file by its path; each folder is a volume that only the containers it is for can see. */
export function newSecrets(now = new Date()) {
  const [authPassword, apiPassword, jwtSecret] = [random(), random(), random()];
  const database = 'database:5432/postgres';
  return {
    'database/postgres-password': random(),
    'database/auth-password': authPassword,
    'database/api-password': apiPassword,
    'auth/auth.env':
      `GOTRUE_DB_DATABASE_URL=postgres://supabase_auth_admin:${authPassword}@${database}\n` +
      `GOTRUE_JWT_SECRET=${jwtSecret}\n`,
    'api/api.env':
      `DATABASE_URL=postgresql://soretoday_api:${apiPassword}@${database}\n` +
      `SUPABASE_JWT_SECRET=${jwtSecret}\n` +
      `SUPABASE_SERVICE_ROLE_KEY=${serviceRoleKey(jwtSecret, now)}\n`,
  };
}

const exists = (path) =>
  access(path).then(
    () => true,
    () => false,
  );

/**
 * Makes the secrets when any of them is missing, all of them anew: they only fit together. That
 * loses nothing but the sign-ins, because the `roles` job sets the passwords at every start.
 * Answers whether it made them.
 */
export async function ensureSecrets(root, now = new Date()) {
  const secrets = Object.entries(newSecrets(now));
  const found = await Promise.all(secrets.map(([path]) => exists(join(root, path))));
  if (found.every(Boolean)) return false;
  for (const [path, content] of secrets) {
    const file = join(root, path);
    await mkdir(dirname(file), { recursive: true });
    // Readable to the other users of the containers this volume is mounted into, and to nobody else.
    await writeFile(`${file}.new`, content, { mode: 0o444 });
    await rename(`${file}.new`, file);
  }
  return true;
}
