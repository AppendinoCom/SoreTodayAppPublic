import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { rowsToBackup } from '../../engine/backup/rows-to-backup.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;

beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

describe('routine folders', () => {
  it('creates, orders, renames and lists folders with their routines', async () => {
    const user = await api.newUser();
    const push = (await api.call(user, 'POST', '/v1/routine-folders', { name: 'Push' })).json();
    const pull = await api.call(user, 'POST', '/v1/routine-folders', { id: 'pull', name: 'Pull' });
    expect(pull.statusCode).toBe(201);
    expect([push.sort_order, pull.json().sort_order]).toEqual([0, 1]);
    const taken = await api.call(user, 'POST', '/v1/routine-folders', { id: 'pull', name: 'X' });
    expect(taken.statusCode).toBe(409);

    await api.call(user, 'POST', '/v1/routines', { id: 'r1', name: 'Rows', folder_id: 'pull' });
    await api.call(user, 'POST', '/v1/routines', { id: 'r2', name: 'Bench' });
    const filed = (await api.call(user, 'PATCH', '/v1/routines/r2', { folder_id: push.id })).json();
    expect(filed.folder_id).toBe(push.id);

    const renamed = (
      await api.call(user, 'PATCH', '/v1/routine-folders/pull', {
        name: 'Pull days',
        sort_order: 0,
      })
    ).json();
    expect(renamed).toMatchObject({ name: 'Pull days', routine_ids: ['r1'] });
    await api.call(user, 'PATCH', `/v1/routine-folders/${push.id}`, { sort_order: 1 });
    const folders = (await api.call(user, 'GET', '/v1/routine-folders')).json().folders;
    expect(folders.map((f: { name: string }) => f.name)).toEqual(['Pull days', 'Push']);
    expect((await api.call(user, 'GET', '/v1/routine-folders/nope')).statusCode).toBe(404);
  });

  it('puts folders and routines in order at once, writing only what moves', async () => {
    const user = await api.newUser();
    for (const id of ['push', 'pull'])
      await api.call(user, 'POST', '/v1/routine-folders', { id, name: id });
    for (const id of ['a', 'b', 'c', 'd'])
      await api.call(user, 'POST', '/v1/routines', { id, name: id });
    const before = await device(api, user).pullAll();
    const order = {
      folder_ids: ['pull', 'push'],
      routines: [
        { id: 'a', folder_id: 'pull' },
        { id: 'c', folder_id: null },
        { id: 'b', folder_id: null },
        { id: 'd', folder_id: null },
      ],
    };
    const arranged = await api.call(user, 'PUT', '/v1/routines/order', order);
    expect(arranged.statusCode, arranged.body).toBe(200);
    expect(arranged.json()).toEqual(order);
    const { routines } = (await api.call(user, 'GET', '/v1/routines')).json();
    expect(routines.map((r: { id: string }) => r.id)).toEqual(['a', 'c', 'b', 'd']);
    const after = await device(api, user).pullAll();
    const versionOf = (rows: typeof after, id: string) =>
      rows.routines?.find((row) => row.id === id)?.updated_at;
    expect(versionOf(after, 'd')).toBe(versionOf(before, 'd'));
    expect(versionOf(after, 'b')).not.toBe(versionOf(before, 'b'));
  });

  it('refuses a routine in a folder that is not there', async () => {
    const user = await api.newUser();
    const bad = await api.call(user, 'POST', '/v1/routines', { name: 'X', folder_id: 'nope' });
    expect(bad.statusCode).toBe(400);
    expect(bad.json().code).toBe('unknown_folder');
    const blank = await api.call(user, 'POST', '/v1/routine-folders', { name: '  ' });
    expect(blank.statusCode).toBe(400);
  });

  it('deletes a folder and keeps its routines, unfiled, for every device', async () => {
    const user = await api.newUser();
    await api.call(user, 'POST', '/v1/routine-folders', { id: 'f', name: 'Legs' });
    await api.call(user, 'POST', '/v1/routines', { id: 'r', name: 'Squat day', folder_id: 'f' });
    await api.call(user, 'POST', '/v1/routines', { id: 'loose', name: 'Arms' });
    expect((await api.call(user, 'DELETE', '/v1/routine-folders/f')).statusCode).toBe(204);
    expect((await api.call(user, 'DELETE', '/v1/routine-folders/f')).statusCode).toBe(404);
    const list = (await api.call(user, 'GET', '/v1/routines')).json().routines;
    expect(list).toMatchObject([
      { id: 'loose', folder_id: null },
      { id: 'r', folder_id: null },
    ]);
    const rows = await device(api, user).pullAll();
    expect(rows.routine_folders?.map((row) => row.deleted)).toEqual([true]);
    const backup = rowsToBackup(rows, '2026-12-08T00:00:00Z');
    expect(backup.routineFolders).toEqual([]);
    expect(backup.routines.map((r) => r.folderId)).toEqual([undefined, undefined]);
  });

  it('syncs folders and the folder of a routine between devices', async () => {
    const user = await api.newUser();
    const at = '2026-12-08T10:00:00.000000Z';
    const result = await device(api, user).push({
      routine_folders: [
        {
          id: 'f',
          updated_at: at,
          data: { name: 'Push', sort_order: 0, created_at: at, edited_at: at },
        },
      ],
      routines: [
        {
          id: 'r',
          updated_at: at,
          data: {
            name: 'Bench',
            document: { id: 'r', name: 'Bench' },
            sort_order: 0,
            created_at: at,
            edited_at: at,
            folder_id: 'f',
          },
        },
      ],
    });
    expect(result).toMatchObject({ applied: 2, rejected: [] });
    const folders = (await api.call(user, 'GET', '/v1/routine-folders')).json().folders;
    expect(folders).toMatchObject([{ id: 'f', name: 'Push', routine_ids: ['r'] }]);
  });
});
