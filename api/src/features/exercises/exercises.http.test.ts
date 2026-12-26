import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi();
});
afterAll(() => api.close());

describe('exercise catalog', () => {
  it('serves the bundled library and searches it', async () => {
    const user = await api.newUser();
    const catalog = await api.call(user, 'GET', '/v1/exercises/catalog');
    expect(catalog.statusCode).toBe(200);
    expect(catalog.json().exercises.length).toBeGreaterThan(1000);
    expect(catalog.json().exercises[0]).toMatchObject({
      id: expect.stringMatching(/^lib\./),
      name: expect.any(String),
      source: 'library',
    });
    const search = await api.call(user, 'GET', '/v1/exercises/search?q=bench%20press');
    expect(search.statusCode).toBe(200);
    expect(search.json().exercises.length).toBeGreaterThan(0);
  });

  it('finds by muscle and equipment, with words of the name or without', async () => {
    const user = await api.newUser();
    const own = { id: 'own-thrust', name: 'Booty Builder', primary_muscles: ['Glutes'] };
    await api.call(user, 'POST', '/v1/exercises', { ...own, equipment: ['machine'] });
    const names = async (query: string): Promise<string[]> => {
      const answer = await api.call(user, 'GET', `/v1/exercises/search?${query}`);
      expect(answer.statusCode, answer.body).toBe(200);
      return answer.json().exercises.map((each: { name: string }) => each.name);
    };
    expect((await names('equipment=leg-press'))[0]).toBe('Sled 45° Leg Press');
    expect(await names('muscle=Glutes&equipment=machine')).toContain('Booty Builder');
    expect(await names('q=calf&equipment=leg-press')).not.toContain('Sled 45° Leg Press');
    expect(await names('equipment=hip-thrust-machine')).toEqual([]);
    for (const wrong of ['', 'muscle=Booty', 'equipment=booty-builder'])
      expect((await api.call(user, 'GET', `/v1/exercises/search?${wrong}`)).statusCode).toBe(400);
  });

  it('says whose movement an exercise shows, and the still of its video', async () => {
    const user = await api.newUser();
    for (const body of [
      { id: 'own-plank', name: 'Plank' },
      { id: 'own-press', name: 'Barbell Incline Press' },
      { id: 'own-plank-video', name: 'Plank', video_url: 'https://youtu.be/y28L1m1PYUQ' },
    ])
      expect((await api.call(user, 'POST', '/v1/exercises', body)).statusCode).toBe(201);
    const { exercises } = (await api.call(user, 'GET', '/v1/exercises/catalog')).json();
    const of = (id: string) => exercises.find((each: { id: string }) => each.id === id);
    const none = { image_url: null, animation_url: null, similar_exercise: null };
    expect(of('own-plank')).toMatchObject({ ...none, movement_id: null, thumbnail_url: null });
    expect(of('own-press')).toMatchObject({ library_id: null, movement_id: '0047' });
    expect(of('lib.2135')).toMatchObject({ ...none, thumbnail_url: null, movement_id: '2135' });
    expect(of('own-plank-video')).toMatchObject({
      ...none,
      thumbnail_url: 'https://img.youtube.com/vi/y28L1m1PYUQ/mqdefault.jpg',
    });
  });
});
