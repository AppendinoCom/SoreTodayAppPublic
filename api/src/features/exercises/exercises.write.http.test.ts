import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi();
});
afterAll(() => api.close());

describe('exercises of your own', () => {
  it('creates one, finds it in the catalog, changes and archives it', async () => {
    const user = await api.newUser();
    const created = await api.call(user, 'POST', '/v1/exercises', {
      name: '  Landmine Press ',
      primary_muscles: ['Shoulders'],
      equipment: ['Barbell'],
      note: '   ',
    });
    expect(created.statusCode).toBe(201);
    const exercise = created.json();
    expect(exercise).toMatchObject({
      name: 'Landmine Press',
      source: 'own',
      primary_muscles: ['Shoulders'],
      note: null,
      is_archived: false,
    });
    const catalog = (await api.call(user, 'GET', '/v1/exercises/catalog')).json();
    expect(catalog.exercises.some((e: { id: string }) => e.id === exercise.id)).toBe(true);

    const changed = await api.call(user, 'PATCH', `/v1/exercises/${exercise.id}`, {
      name: 'Half-kneeling Landmine Press',
      input_mode: 'numeric',
      video_url: 'https://example.com/landmine',
    });
    expect(changed.statusCode).toBe(200);
    expect(changed.json()).toMatchObject({
      name: 'Half-kneeling Landmine Press',
      primary_muscles: ['Shoulders'],
      input_mode: 'numeric',
    });
    const archived = await api.call(user, 'PATCH', `/v1/exercises/${exercise.id}`, {
      is_archived: true,
    });
    expect(archived.json().is_archived).toBe(true);
  });

  it('refuses a blank name, a taken id and a change to an exercise not there', async () => {
    const user = await api.newUser();
    expect((await api.call(user, 'POST', '/v1/exercises', { name: ' ' })).statusCode).toBe(400);
    const first = await api.call(user, 'POST', '/v1/exercises', { id: 'own-1', name: 'One' });
    expect(first.statusCode).toBe(201);
    const again = await api.call(user, 'POST', '/v1/exercises', { id: 'own-1', name: 'Two' });
    expect(again.statusCode).toBe(409);
    const missing = await api.call(user, 'PATCH', '/v1/exercises/none', { name: 'X' });
    expect(missing.statusCode).toBe(404);
    const other = await api.newUser();
    const foreign = await api.call(other, 'PATCH', '/v1/exercises/own-1', { name: 'Mine' });
    expect(foreign.statusCode).toBe(404);
  });

  it('logs one by time and distance, and renaming it keeps that and its muscles', async () => {
    const user = await api.newUser();
    const created = await api.call(user, 'POST', '/v1/exercises', {
      name: 'Sled push',
      primary_muscles: ['Quads', 'Glutes'],
      equipment: ['Sled', 'Rope'],
      input_mode: 'distance',
    });
    expect(created.statusCode, created.body).toBe(201);
    const renamed = await api.call(user, 'PATCH', `/v1/exercises/${created.json().id}`, {
      name: 'Sled drag',
    });
    expect(renamed.json()).toMatchObject({
      name: 'Sled drag',
      primary_muscles: ['Quads', 'Glutes'],
      equipment: ['Sled', 'Rope'],
      input_mode: 'distance',
    });
  });
});

describe('any exercise', () => {
  const press = { id: 'own-press', name: 'Smith thing' };

  it('is told in full, one of the library too', async () => {
    const user = await api.newUser();
    const bench = (await api.call(user, 'GET', '/v1/exercises/lib.0025')).json();
    expect(bench).toMatchObject({ source: 'library', updated_at: null, counts_from: null });
    expect(bench.instructions.length).toBeGreaterThan(2);
    expect((await api.call(user, 'GET', '/v1/exercises/lib.none')).statusCode).toBe(404);
  });

  it('takes a video, and one of the library nothing else', async () => {
    const user = await api.newUser();
    const at = '/v1/exercises/lib.0025';
    const video = 'https://youtu.be/abc';
    const changed = await api.call(user, 'PATCH', at, { video_url: video });
    expect(changed.json()).toMatchObject({ source: 'library', library_id: '0025' });
    const now = (await api.call(user, 'GET', at)).json();
    expect(now.video_url).toBe(video);
    expect(now.instructions.length).toBeGreaterThan(2);
    const renamed = await api.call(user, 'PATCH', at, { name: 'Mine' });
    expect(renamed.json().code).toBe('not_own');
    const taken = await api.call(user, 'PATCH', at, { video_url: null });
    expect(taken.json().video_url).toBeNull();
  });

  it('keeps the long steps of the library when its row is written', async () => {
    const user = await api.newUser();
    const at = '/v1/exercises/lib.0429';
    const { instructions } = (await api.call(user, 'GET', at)).json();
    const video = await api.call(user, 'PATCH', at, { video_url: 'https://example.com/v' });
    expect(video.statusCode, video.body).toBe(200);
    expect(video.json().instructions).toEqual(instructions);
  });

  it('is paired with one of the library and taken back', async () => {
    const user = await api.newUser();
    await api.call(user, 'POST', '/v1/exercises', press);
    await api.call(user, 'POST', '/v1/exercises', { id: 'own-other', name: 'Other' });
    const pair = (id: string, exercise_id: string | null) =>
      api.call(user, 'PUT', `/v1/exercises/${id}/library`, { exercise_id });
    const paired = (await pair(press.id, 'lib.0025')).json();
    expect(paired).toMatchObject({ name: press.name, source: 'own', library_id: '0025' });
    expect(paired.primary_muscles.length).toBeGreaterThan(0);
    expect(paired.instructions.length).toBeGreaterThan(2);
    // One paired already stands for its twin; one that is not is nobody's.
    expect((await pair('own-other', press.id)).json().library_id).toBe('0025');
    const back = (await pair(press.id, null)).json();
    expect(back).toMatchObject({ library_id: '-', instructions: [] });
    expect((await pair('own-other', press.id)).json().code).toBe('not_library');
    expect((await pair('lib.0025', 'lib.0031')).json().code).toBe('not_pairable');
    expect((await pair('none', 'lib.0031')).statusCode).toBe(404);
  });

  it('counts from a moment on, and from all its workouts again', async () => {
    const user = await api.newUser();
    const at = '/v1/exercises/lib.0025';
    const from = '2026-12-01T18:00:00.000000Z';
    const set = (counts_from: string | null) =>
      api.call(user, 'PUT', `${at}/reference`, { counts_from });
    const read = async () => (await api.call(user, 'GET', at)).json().counts_from;
    expect((await set(from)).json()).toEqual({ counts_from: from });
    expect(await read()).toBe(from);
    expect((await set(null)).statusCode).toBe(200);
    expect(await read()).toBeNull();
    await set(from);
    expect(await read()).toBe(from);
    const none = await api.call(user, 'PUT', '/v1/exercises/none/reference', { counts_from: from });
    expect(none.statusCode).toBe(404);
  });
});
