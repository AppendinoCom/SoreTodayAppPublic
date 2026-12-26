import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

type Body = Record<string, unknown>;
interface Answer {
  status: number;
  body: Body & {
    id: string;
    gyms: Body[];
    gym: Body | null;
    exercises: Body[];
    presets: { equipment: string[] }[];
  };
}

async function lifter() {
  const user = await api.newUser();
  const call = async (
    method: 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE',
    path: string,
    body?: unknown,
  ) => {
    const answer = await api.call(user, method, `/v1/gyms${path}`, body);
    return {
      status: answer.statusCode,
      body: answer.body === '' ? null : answer.json(),
    } as unknown as Answer;
  };
  const create = async (name: string, equipment: string[] = ['dumbbell'], rest: Body = {}) => {
    const { status, body } = await call('POST', '', { name, equipment, ...rest });
    expect(status, JSON.stringify(body)).toBe(201);
    return body;
  };
  const settings = async () => {
    const answer = (await api.call(user, 'GET', '/v1/settings')).json() as {
      settings: { key: string; value: unknown }[];
    };
    return Object.fromEntries(answer.settings.map(({ key, value }) => [key, value]));
  };
  return { user, call, create, settings, phone: device(api, user) };
}

describe('gyms from the web', () => {
  it('creates gyms one after another; the first becomes the gym trained at', async () => {
    const { call, create, settings } = await lifter();
    const city = await create('City Gym', ['treadmill', 'bench', 'dumbbell'], { note: '  ' });
    expect(city).toMatchObject({
      position: 0,
      note: null,
      weights: null,
      // In the order of the catalogue, as the app writes it; "bench" is a word of an older gym.
      equipment: ['dumbbell', 'flat-bench', 'adjustable-bench', 'treadmill'],
    });
    expect(city.id).toMatch(/^gym-/);
    expect(await create('Home')).toMatchObject({ position: 1 });
    expect((await call('GET', '')).body.gyms.map((gym) => gym['name'])).toEqual([
      'City Gym',
      'Home',
    ]);
    expect(await settings()).toEqual({ activeGym: city.id });
    expect((await call('POST', '', { id: city.id, name: 'Again' })).status).toBe(409);
  });

  it('writes the document the app reads, weights and bands included', async () => {
    const { create, phone } = await lifter();
    const weights = {
      dumbbells: [2, 4, 6],
      kettlebells: [16, 24],
      kettlebellCounts: [{ kg: 16, count: 2 }],
      plates: { bar: 20, dumbbell: 2, otherBar: 8, plates: [20, 10, 5] },
      stack: { min: 5, max: 120, step: 5 },
      bands: [{ color: '#D94141', name: 'Light', minKg: 7, maxKg: 16, count: 2 }],
    };
    const gym = await create('City Gym', ['dumbbell'], { weights, note: 'Open until 22:00' });
    const pulled = await phone.pull();
    expect(pulled.rows.gyms?.[0]).toMatchObject({
      id: gym.id,
      data: {
        name: 'City Gym',
        equipment: ['dumbbell'],
        position: 0,
        note: 'Open until 22:00',
        weights,
      },
    });
  });

  it('changes only what is sent and keeps what a newer app wrote', async () => {
    const { call, phone } = await lifter();
    const data = {
      name: 'Gym',
      equipment: ['hoverboard', 'dumbbell'],
      position: 4,
      note: 'Downstairs',
      weights: { stack: { min: 5, max: 100, step: 5 }, sandbags: [10] },
    };
    await phone.push({ gyms: [{ id: 'gym-1', updated_at: '2026-12-05T10:00:00.000000Z', data }] });
    const renamed = await call('PATCH', '/gym-1', { name: ' New name ' });
    expect(renamed.body).toMatchObject({ ...data, name: 'New name', items: ['dumbbell'] });
    const equipped = await call('PATCH', '/gym-1', {
      equipment: ['hoverboard', 'pool', 'barbell'],
    });
    expect(equipped.body['equipment']).toEqual(['barbell', 'pool', 'hoverboard']);
    expect((await call('PATCH', '/gym-1', { note: null, weights: null })).body).toMatchObject({
      name: 'New name',
      note: null,
      weights: null,
    });
    expect((await call('PATCH', '/gym-2', { name: 'X' })).status).toBe(404);
    expect(
      (await call('PATCH', '/gym-1', { weights: { stack: { min: 5, max: 5, step: 1 } } })).status,
    ).toBe(400);
  });

  it('duplicates a gym behind the others and trains on at the same one', async () => {
    const { call, create, settings } = await lifter();
    const gym = await create('City Gym', ['kettlebell'], {
      note: 'N',
      weights: { kettlebells: [16] },
    });
    const { status, body: copy } = await call('POST', `/${gym.id}/duplicate`);
    expect(status).toBe(201);
    expect(copy).toMatchObject({
      name: 'City Gym (copy)',
      position: 1,
      equipment: ['kettlebell'],
      note: 'N',
      weights: { kettlebells: [16] },
    });
    expect(copy['id']).not.toBe(gym.id);
    expect(await settings()).toEqual({ activeGym: gym.id });
    expect((await call('POST', '/nope/duplicate')).status).toBe(404);
  });

  it('gives the place of a deleted usual gym to the first of the others', async () => {
    const { call, create, settings, phone } = await lifter();
    const [city, home, park] = [await create('City'), await create('Home'), await create('Park')];
    expect((await call('DELETE', `/${park.id}`)).status).toBe(204);
    expect(await settings()).toEqual({ activeGym: city.id });
    expect((await call('DELETE', `/${city.id}`)).status).toBe(204);
    expect(await settings()).toEqual({ activeGym: home.id });
    expect((await call('DELETE', `/${home.id}`)).status).toBe(204);
    expect(await settings()).toEqual({});
    expect((await call('DELETE', `/${home.id}`)).status).toBe(404);
    const gone = (await phone.pull()).rows.gyms ?? [];
    expect(gone.map((row) => row.deleted)).toEqual([true, true, true]);
  });
});

describe('where the lifter trains', () => {
  it('is the usual gym, another one for today, or a ready-made one on a day away', async () => {
    const { call, create, settings } = await lifter();
    expect((await call('GET', '/active')).body).toEqual({
      gym: null,
      usual_gym_id: null,
      only_today: false,
      travel: null,
    });
    const [city, home] = [await create('City', ['barbell']), await create('Home')];
    expect((await call('GET', '/active')).body).toMatchObject({
      gym: { id: city.id, name: 'City', items: ['barbell'], weights: null },
      only_today: false,
    });
    const today = await call('PUT', '/active', { gym_id: home.id, only_today: true });
    expect(today.body).toMatchObject({
      gym: { id: home.id },
      usual_gym_id: city.id,
      only_today: true,
    });
    expect(await settings()).toMatchObject({
      activeGym: city.id,
      gymForToday: { day: '2026-12-06', gym: home.id },
    });
    const away = await call('PUT', '/active', { travel: 'hotel' });
    expect(away.body).toMatchObject({
      gym: { id: 'travel-hotel', name: 'Hotel gym' },
      usual_gym_id: city.id,
      only_today: true,
      travel: 'hotel',
    });
    // The usual gym for today is no choice at all.
    await call('PUT', '/active', { gym_id: city.id, only_today: true });
    expect(await settings()).toEqual({ activeGym: city.id });
  });

  it('forgets the choice for today when the usual gym changes', async () => {
    const { call, create, settings } = await lifter();
    const [, home] = [await create('City'), await create('Home')];
    await call('PUT', '/active', { travel: 'outdoors' });
    await call('PUT', '/active', { gym_id: home.id });
    expect(await settings()).toEqual({ activeGym: home.id });
    expect((await call('PUT', '/active', { gym_id: null })).body['gym']).toBeNull();
    expect(await settings()).toEqual({});
    expect((await call('PUT', '/active', { gym_id: 'nope' })).status).toBe(404);
    expect((await call('PUT', '/active', { travel: 'moon' })).status).toBe(400);
  });

  it('says which exercises are out of reach there, and what is missing', async () => {
    const { call, create } = await lifter();
    expect((await call('GET', '/active/out-of-reach')).body.exercises).toEqual([]);
    await create('Home', ['dumbbell']);
    const { exercises } = (await call('GET', '/active/out-of-reach')).body;
    expect(exercises.length).toBeGreaterThan(100);
    const listed = new Map(exercises.map((each) => [each['exercise_id'], each['equipment']]));
    expect([...listed.values()]).not.toContainEqual([]);
    await call('PATCH', `/${(await call('GET', '')).body.gyms[0]!['id'] as string}`, {
      equipment: (await call('GET', '/equipment')).body.presets[0]!.equipment,
    });
    expect((await call('GET', '/active/out-of-reach')).body.exercises.length).toBeLessThan(
      exercises.length,
    );
  });
});
