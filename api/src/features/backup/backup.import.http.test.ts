import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { SAMPLE_BACKUP } from '../../engine/backup/sample-backup.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-06T09:00:00Z') });
});
afterAll(() => api.close());

describe('backup import', () => {
  it('imports an app backup and exports it back unchanged', async () => {
    const user = await api.newUser();
    const imported = await api.call(user, 'POST', '/v1/backup', SAMPLE_BACKUP);
    expect(imported.statusCode).toBe(200);
    expect(imported.json().imported_rows).toBeGreaterThan(0);
    expect(imported.json().unchanged_rows).toBe(0);

    const exported = await api.call(user, 'GET', '/v1/backup');
    expect(exported.statusCode).toBe(200);
    expect(exported.json()).toEqual({ ...SAMPLE_BACKUP, exportedAt: '2026-12-06T09:00:00.000Z' });

    const again = await api.call(user, 'POST', '/v1/backup', SAMPLE_BACKUP);
    expect(again.statusCode).toBe(200);
    expect(again.json().imported_rows).toBe(0);
    expect(again.json().unchanged_rows).toBeGreaterThan(0);
  });

  it('refuses a damaged file and rolls back when the server has newer rows', async () => {
    const user = await api.newUser();
    const invalid = await api.call(user, 'POST', '/v1/backup', { format: 'nope', version: 3 });
    expect(invalid.statusCode).toBe(400);
    expect(invalid.json().code).toBe('validation_failed');

    const newer = await api.call(user, 'POST', '/v1/routines', {
      id: 'routine-b',
      name: 'Newer routine',
    });
    expect(newer.statusCode).toBe(201);
    const conflict = await api.call(user, 'POST', '/v1/backup', SAMPLE_BACKUP);
    expect(conflict.statusCode).toBe(409);
    expect(conflict.json().code).toBe('backup_conflict');
    const routines = (await api.call(user, 'GET', '/v1/routines')).json().routines;
    expect(routines.map((routine: { name: string }) => routine.name)).toEqual(['Newer routine']);
    expect((await api.call(user, 'GET', '/v1/workouts')).json().workouts).toEqual([]);
  });

  it('needs a signed-in session, not an API key', async () => {
    const user = await api.newUser();
    const created = await api.call(user, 'POST', '/v1/api-keys', {
      name: 'Import key',
      scopes: ['write'],
    });
    const key = created.json().key as string;
    const response = await api.withKey(key, 'POST', '/v1/backup', SAMPLE_BACKUP);
    expect(response.statusCode).toBe(403);
    expect(response.json().code).toBe('session_required');
  });
});
