import { describe, expect, it } from 'vitest';
import { buildPoolConnection, normalizePem, stripSslParams } from './ssl.js';

const url = 'postgresql://postgres.ref:p%40ss@aws-0.pooler.supabase.com:5432/postgres';
const pem = '-----BEGIN CERTIFICATE-----\nMIIB\n-----END CERTIFICATE-----';

describe('buildPoolConnection', () => {
  it('leaves the URL alone in default mode (local Supabase without TLS)', () => {
    expect(buildPoolConnection(`${url}?sslmode=disable`, { mode: 'default' })).toEqual({
      connectionString: `${url}?sslmode=disable`,
    });
  });

  it('verifies the certificate against the supplied CA', () => {
    const result = buildPoolConnection(url, { mode: 'verify', caCert: pem });
    expect(result.ssl).toEqual({ ca: pem, rejectUnauthorized: true });
    expect(result.connectionString).toBe(url);
  });

  it('removes sslmode from the URL so it cannot override the ssl object', () => {
    const result = buildPoolConnection(`${url}?sslmode=no-verify&application_name=x`, {
      mode: 'verify',
      caCert: pem,
    });
    expect(result.connectionString).toBe(`${url}?application_name=x`);
    expect(result.ssl).toMatchObject({ rejectUnauthorized: true });
  });

  it('reads the CA from a file when only the path is set', () => {
    const result = buildPoolConnection(url, { mode: 'verify', caCertPath: '/ca.crt' }, (path) => {
      expect(path).toBe('/ca.crt');
      return `${pem}\n`;
    });
    expect(result.ssl).toEqual({ ca: pem, rejectUnauthorized: true });
  });

  it('rejects an empty CA instead of falling back to unverified TLS', () => {
    expect(() => buildPoolConnection(url, { mode: 'verify', caCert: '  ' })).toThrow(/PEM/);
  });

  it('turns verification off only in explicit insecure mode', () => {
    const result = buildPoolConnection(`${url}?sslmode=require`, { mode: 'insecure' });
    expect(result.ssl).toEqual({ rejectUnauthorized: false });
    expect(result.connectionString).toBe(url);
  });
});

describe('helpers', () => {
  it('accepts PEM written with literal \\n sequences', () => {
    expect(normalizePem(pem.replace(/\n/g, '\\n'))).toBe(pem);
  });

  it('strips every ssl-related URL parameter', () => {
    expect(stripSslParams(`${url}?sslmode=verify-full&sslrootcert=/x&ssl=true`)).toBe(url);
  });
});
