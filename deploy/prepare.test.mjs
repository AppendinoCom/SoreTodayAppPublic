/* global Buffer */
import assert from 'node:assert/strict';
import { createHmac } from 'node:crypto';
import { mkdtemp, readFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { ensureSecrets, newSecrets, serviceRoleKey } from './secrets.mjs';
import { checkSettings } from './settings.mjs';

const settings = { PUBLIC_URL: 'https://train.example.com', SOURCE_URL: 'https://example.com/src' };
const valueOf = (file, name) => new RegExp(`^${name}=(.*)$`, 'm').exec(file)?.[1];

test('the settings of the first start and of a server with a domain are fine', () => {
  assert.deepEqual(checkSettings({ PUBLIC_URL: 'http://localhost:8080' }).errors, []);
  assert.deepEqual(checkSettings(settings).errors, []);
});

test('an address the app would refuse stops the start', () => {
  for (const address of [
    '',
    'train.example.com',
    'http://train.example.com',
    'http://192.168.1.5',
  ]) {
    assert.equal(checkSettings({ ...settings, PUBLIC_URL: address }).errors.length, 1, address);
  }
  const [error] = checkSettings({ ...settings, PUBLIC_URL: 'https://train.example.com/' }).errors;
  assert.match(error, /https:\/\/train\.example\.com$/);
});

test('mail needs an address to come from', () => {
  assert.equal(checkSettings({ ...settings, SMTP_HOST: 'mail.example.com' }).errors.length, 1);
  const mail = { SMTP_HOST: 'mail.example.com', SMTP_FROM: 'gym@example.com' };
  assert.deepEqual(checkSettings({ ...settings, ...mail }), { errors: [], notes: [] });
});

test('both sides of the sign-in and of the database get the same secrets', () => {
  const secrets = newSecrets();
  const [auth, api] = [secrets['auth/auth.env'], secrets['api/api.env']];
  assert.equal(valueOf(auth, 'GOTRUE_JWT_SECRET'), valueOf(api, 'SUPABASE_JWT_SECRET'));
  assert.ok(auth.includes(`:${secrets['database/auth-password']}@`));
  assert.ok(api.includes(`:${secrets['database/api-password']}@`));
  assert.notEqual(newSecrets()['database/api-password'], secrets['database/api-password']);
});

test('the service-role key is signed with the secret of the sign-in', () => {
  const [header, claims, signature] = serviceRoleKey('secret', new Date(0)).split('.');
  assert.deepEqual(JSON.parse(Buffer.from(claims, 'base64url').toString()), {
    role: 'service_role',
    iat: 0,
    exp: 315360000,
  });
  const expected = createHmac('sha256', 'secret').update(`${header}.${claims}`).digest('base64url');
  assert.equal(signature, expected);
});

test('secrets are made once, and all of them again when one is gone', async () => {
  const root = await mkdtemp(join(tmpdir(), 'secrets-'));
  try {
    const read = () => readFile(join(root, 'api/api.env'), 'utf8');
    assert.equal(await ensureSecrets(root), true);
    const first = await read();
    assert.equal(await ensureSecrets(root), false);
    assert.equal(await read(), first);
    await rm(join(root, 'auth/auth.env'), { force: true });
    assert.equal(await ensureSecrets(root), true);
    assert.notEqual(await read(), first);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});
