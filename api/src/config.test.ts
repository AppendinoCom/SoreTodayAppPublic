import { describe, expect, it } from 'vitest';
import { loadConfig } from './config.js';

const base = {
  DATABASE_URL: 'postgresql://postgres:postgres@127.0.0.1:54322/postgres',
  SUPABASE_URL: 'https://ref.supabase.co/',
};

describe('loadConfig', () => {
  it('derives the issuer and the JWKS URL from the Supabase URL', () => {
    const config = loadConfig(base);
    expect(config.jwtIssuer).toBe('https://ref.supabase.co/auth/v1');
    expect(config.jwksUrl).toBe('https://ref.supabase.co/auth/v1/.well-known/jwks.json');
    expect(config.sync).toEqual({ pushMaxRows: 1000, pullMaxRows: 1000 });
  });

  it('reaches Supabase on an address of its own, and tells everybody else the public one', () => {
    const config = loadConfig({ ...base, SUPABASE_INTERNAL_URL: 'http://web:8081/' });
    expect(config.supabaseUrl).toBe('https://ref.supabase.co');
    expect(config.supabaseInternalUrl).toBe('http://web:8081');
    expect(config.jwtIssuer).toBe('https://ref.supabase.co/auth/v1');
    expect(config.jwksUrl).toBe('http://web:8081/auth/v1/.well-known/jwks.json');
    expect(loadConfig(base).supabaseInternalUrl).toBe('https://ref.supabase.co');
  });

  it('refuses to start without a database URL', () => {
    expect(() => loadConfig({ SUPABASE_URL: base.SUPABASE_URL })).toThrow();
  });

  it('refuses production without a database CA', () => {
    expect(() => loadConfig({ ...base, NODE_ENV: 'production' })).toThrow(/DATABASE_CA_CERT/);
    const config = loadConfig({ ...base, NODE_ENV: 'production', DATABASE_CA_CERT: 'pem' });
    expect(config.databaseSsl.mode).toBe('verify');
  });

  it('reads an empty value as not set, as .env.example leaves them', () => {
    const config = loadConfig({
      ...base,
      SUPABASE_JWT_ISSUER: '',
      SUPABASE_JWT_SECRET: '',
      SUPABASE_SERVICE_ROLE_KEY: '',
      EXERCISE_LIBRARY_PATH: '',
      CORS_ORIGINS: '',
    });
    expect(config.jwtIssuer).toBe('https://ref.supabase.co/auth/v1');
    expect(config.serviceRoleKey).toBeUndefined();
    expect(config.exerciseLibraryPath).toBeUndefined();
  });

  it('names nobody as an owner of the ready-made plans unless told, and only by user id', () => {
    expect(loadConfig(base).planCatalog).toEqual({ path: undefined, ownerUserIds: [] });
    const ids = ' 7B1F0C52-6A53-4C0E-9D0F-0D5F6F0A1C11, 0b8e1f0a-3a0e-4d53-8f0e-7d1f5a0b2c22';
    expect(loadConfig({ ...base, PLAN_CATALOG_OWNER_IDS: ids }).planCatalog.ownerUserIds).toEqual([
      '7b1f0c52-6a53-4c0e-9d0f-0d5f6f0a1c11',
      '0b8e1f0a-3a0e-4d53-8f0e-7d1f5a0b2c22',
    ]);
    expect(() => loadConfig({ ...base, PLAN_CATALOG_OWNER_IDS: 'me@example.com' })).toThrow();
  });

  it('reads the deployed commit from Render, null elsewhere', () => {
    expect(loadConfig(base).commit).toBeNull();
    expect(loadConfig({ ...base, RENDER_GIT_COMMIT: 'abc1234' }).commit).toBe('abc1234');
  });

  it('revokes Sign in with Apple with a whole key, and does not start with a part of one', () => {
    expect(loadConfig(base).appleSignIn).toEqual({
      key: null,
      clientIds: ['com.soretoday.app', 'com.techcloud.soretoday'],
    });
    const key = { APPLE_TEAM_ID: 'TEAM', APPLE_KEY_ID: 'KEY', APPLE_PRIVATE_KEY: 'pem' };
    expect(loadConfig({ ...base, ...key, APPLE_CLIENT_IDS: 'a.b, c.d' }).appleSignIn).toEqual({
      key: { teamId: 'TEAM', keyId: 'KEY', privateKey: 'pem' },
      clientIds: ['a.b', 'c.d'],
    });
    expect(() => loadConfig({ ...base, ...key, APPLE_KEY_ID: '' })).toThrow(/none of them/);
  });

  it('knows the reviewers’ demo account, with a code of digits only', () => {
    expect(loadConfig(base).review).toEqual({ email: null, code: null });
    const review = { REVIEW_EMAIL: 'Review@example.test', REVIEW_LOGIN_CODE: '80412975' };
    expect(loadConfig({ ...base, ...review }).review).toEqual({
      email: 'review@example.test',
      code: '80412975',
    });
    expect(loadConfig({ ...base, ...review, REVIEW_LOGIN_CODE: '' }).review.code).toBeNull();
    for (const REVIEW_LOGIN_CODE of ['123456', 'letters-and-1']) {
      expect(() => loadConfig({ ...base, ...review, REVIEW_LOGIN_CODE })).toThrow(/8 digits/);
    }
  });

  it('mails sign-in codes with all of its mail settings, and does not start with only some', () => {
    expect(loadConfig(base).signInMail).toBeNull();
    const mail = {
      ...{ SEND_EMAIL_HOOK_SECRET: 'v1,whsec_c2VjcmV0', MS_GRAPH_TENANT_ID: 't' },
      ...{ MS_GRAPH_CLIENT_ID: 'c', MS_GRAPH_CLIENT_SECRET: 's' },
      ...{
        MAIL_SENDER_MAILBOX: 'contact@example.test',
        MAIL_FROM_ADDRESS: 'no-reply@example.test',
      },
    };
    expect(loadConfig({ ...base, ...mail }).signInMail).toMatchObject({
      hookSecret: 'v1,whsec_c2VjcmV0',
      graph: { senderMailbox: 'contact@example.test' },
    });
    expect(() => loadConfig({ ...base, ...mail, MS_GRAPH_CLIENT_SECRET: '' })).toThrow(/none of/);
  });
});
