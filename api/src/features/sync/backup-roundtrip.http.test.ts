import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { backupToBatch } from '../../engine/backup/backup-to-rows.js';
import { rowsToBackup } from '../../engine/backup/rows-to-backup.js';
import { SAMPLE_BACKUP } from '../../engine/backup/sample-backup.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
let user: string;
beforeAll(async () => {
  api = await startTestApi({ now: () => new Date('2026-12-06T00:00:00Z') });
  user = await api.newUser();
  const answer = await device(api, user).push(backupToBatch(SAMPLE_BACKUP));
  expect(answer.rejected).toEqual([]);
});
afterAll(() => api.close());

describe('a backup exported by the app', () => {
  it('goes up as one push and comes back unchanged on a new device', async () => {
    const rows = await device(api, user).pullAll();
    expect(rowsToBackup(rows, SAMPLE_BACKUP.exportedAt)).toEqual(SAMPLE_BACKUP);
  });

  it('comes back unchanged through small pages too', async () => {
    const rows = await device(api, user).pullAll(4);
    expect(rowsToBackup(rows, SAMPLE_BACKUP.exportedAt)).toEqual(SAMPLE_BACKUP);
  });

  it('changes nothing when pushed again', async () => {
    const again = await device(api, user).push(backupToBatch(SAMPLE_BACKUP));
    expect(again.applied).toBe(0);
    expect(again.rejected).toEqual([]);
  });
});

describe('read endpoints', () => {
  it('lists workouts latest first with exercises and sets in sheet order', async () => {
    const page = (await api.call(user, 'GET', '/v1/workouts?limit=1')).json();
    expect(page.workouts.map((w: { id: string }) => w.id)).toEqual(['w-free']);
    expect(page.next).not.toBeNull();
    const next = (
      await api.call(user, 'GET', `/v1/workouts?limit=1&before=${encodeURIComponent(page.next)}`)
    ).json();
    expect(next.workouts.map((w: { id: string }) => w.id)).toEqual(['w-program']);
    // The lifter moved the plank before the bench: the list keeps that order, as the workout does.
    const { exercises } = next.workouts[0];
    expect(exercises.map((e: { exercise_id: string }) => e.exercise_id)).toEqual([
      'plank-hold',
      'lib.bench-press',
    ]);
    const { sets } = exercises[1];
    expect(sets.map((s: { type: string; set_index: number }) => `${s.type}${s.set_index}`)).toEqual(
      ['warmup0', 'warmup1', 'working0', 'working1'],
    );
    expect(sets.map((s: { rir: number | null }) => s.rir)).toEqual([null, null, 2, null]);
    expect(sets[3].logged_at).toBe('2026-12-01T07:18:00.123456Z');
  });

  it('answers 404 for a workout that is not there', async () => {
    const response = await api.call(user, 'GET', '/v1/workouts/nope');
    expect(response.statusCode).toBe(404);
    expect(response.headers['content-type']).toContain('application/problem+json');
    expect(response.json().code).toBe('not_found');
  });

  it("lists routines in the lifter's order", async () => {
    const { routines } = (await api.call(user, 'GET', '/v1/routines')).json();
    expect(routines.map((r: { id: string }) => r.id)).toEqual(['routine-b', 'routine-a']);
    const one = (await api.call(user, 'GET', '/v1/routines/routine-b')).json();
    expect(one.document.slots[0].id).toBe('rb.1');
  });

  it('shows programs with their run and changes', async () => {
    const { programs } = (await api.call(user, 'GET', '/v1/programs')).json();
    expect(programs.map((p: { id: string; run: unknown }) => [p.id, p.run !== null])).toEqual([
      ['shared.full-body', false],
      ['own.unused', false],
      ['own.two-day', true],
    ]);
    const program = (await api.call(user, 'GET', '/v1/programs/own.two-day')).json();
    expect(program.run).toMatchObject({ is_active: true, next_day_id: 'd2' });
    expect(program.changes).toHaveLength(2);
    expect(program.original).toBeNull();
    const edited = (await api.call(user, 'GET', '/v1/programs/shared.full-body')).json();
    expect(edited.original.name).toBe('Full Body');
    const unchanged = (await api.call(user, 'GET', '/v1/programs/own.unused')).json();
    expect(unchanged.original).toEqual(unchanged.document);
  });

  it("lists the lifter's exercises", async () => {
    const { exercises } = (await api.call(user, 'GET', '/v1/exercises')).json();
    expect(exercises.map((e: { id: string }) => e.id)).toEqual([
      'own.band-pull-apart',
      'lib.bench-press',
      'plank-hold',
    ]);
    const plank = (await api.call(user, 'GET', '/v1/exercises/plank-hold')).json();
    expect(plank).toMatchObject({ source: 'program', input_mode: 'time', is_archived: true });
  });

  it('reports a healthy database', async () => {
    const response = await api.anonymous('GET', '/health');
    expect(response.json()).toMatchObject({ status: 'ok', database: 'ok' });
    expect(response.headers['x-request-id']).toBeTruthy();
  });
});
