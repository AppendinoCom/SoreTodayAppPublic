import { readdir, readFile } from 'node:fs/promises';
import { describe, expect, it } from 'vitest';
import { buildApp } from './app.js';
import { createDatabase } from './db/database.js';
import { pruneUnreferencedSchemas } from './openapi/prune-schemas.js';
import { createTestConfig } from './testing/test-config.js';

describe('app', () => {
  it('reports a database it cannot reach', async () => {
    const db = createDatabase('postgresql://postgres:postgres@127.0.0.1:1/postgres');
    const app = await buildApp(createTestConfig(), { db });
    try {
      const response = await app.inject({ method: 'GET', url: '/health' });
      expect(response.statusCode).toBe(503);
      expect(response.json()).toEqual({
        status: 'degraded',
        database: 'unreachable',
        commit: null,
      });
    } finally {
      await app.close();
      await db.destroy();
    }
  });

  it('answers unknown paths with a problem', async () => {
    const app = await buildApp(createTestConfig());
    const response = await app.inject({ method: 'GET', url: '/v1/nothing' });
    expect(response.statusCode).toBe(404);
    expect(response.json()).toMatchObject({ code: 'not_found', status: 404 });
    await app.close();
  });

  it('lets the web portal send PUT for the weekly plan from its origin', async () => {
    const app = await buildApp(createTestConfig());
    try {
      const response = await app.inject({
        method: 'OPTIONS',
        url: '/v1/planned-sessions/x',
        headers: {
          origin: 'http://localhost:3000',
          'access-control-request-method': 'PUT',
          'access-control-request-headers': 'authorization,content-type',
        },
      });
      expect(response.statusCode).toBe(204);
      expect(response.headers['access-control-allow-methods']).toContain('PUT');
      expect(response.headers['access-control-allow-origin']).toBe('http://localhost:3000');
    } finally {
      await app.close();
    }
  });

  it('has the OpenAPI document of api/openapi in step with the code', async () => {
    const app = await buildApp(createTestConfig());
    await app.ready();
    const committed = JSON.parse(
      await readFile(new URL('../openapi/openapi.json', import.meta.url), 'utf8'),
    );
    expect(pruneUnreferencedSchemas(app.swagger())).toEqual(committed);
    await app.close();
  });

  // The later of two schemas under one name would take the place of the first without a word.
  it('gives every schema of the document a name of its own', async () => {
    const root = new URL('.', import.meta.url);
    const files = (await readdir(root, { recursive: true })).filter((file) => file.endsWith('.ts'));
    const sources = await Promise.all(files.map((file) => readFile(new URL(file, root), 'utf8')));
    const names = sources.flatMap((source) =>
      [...source.matchAll(/\.meta\(\{\s*id: '(\w+)'/g)].map(([, name]) => name),
    );
    expect(names.length).toBeGreaterThan(50);
    expect(names.filter((name, index) => names.indexOf(name) !== index)).toEqual([]);
  });
});
