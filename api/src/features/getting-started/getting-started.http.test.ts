import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

const standing = async (user: string) =>
  (await api.call(user, 'GET', '/v1/getting-started')).json();
const set = (user: string, changes: Record<string, unknown>) =>
  api.call(user, 'PATCH', '/v1/settings', { changes });
const done = (view: { steps: { step: string; done: boolean }[] }) =>
  view.steps.filter((each) => each.done).map((each) => each.step);

describe('getting started', () => {
  it('needs the first start on an empty account, and opens where it was left', async () => {
    const user = await api.newUser();
    expect(await standing(user)).toEqual({
      setup_needed: true,
      setup_step: null,
      list_shown: false,
      steps: [
        { step: 'gym', done: false },
        { step: 'plan', done: false },
        { step: 'history', done: false },
        { step: 'workout', done: false },
      ],
    });
    await set(user, { 'onboarding.step': 'days' });
    expect(await standing(user)).toMatchObject({ setup_needed: true, setup_step: 'days' });
  });

  it('is over once any device finished it, and lists the first steps until hidden', async () => {
    const user = await api.newUser();
    await set(user, { 'onboarding.completed': true, 'onboarding.step': null });
    expect(await standing(user)).toMatchObject({
      setup_needed: false,
      setup_step: null,
      list_shown: true,
    });
    await set(user, { 'onboarding.checklistDismissed': true });
    expect(await standing(user)).toMatchObject({ setup_needed: false, list_shown: false });
  });

  it('ticks off a gym, a plan and the history, and ends with the first workout', async () => {
    const user = await api.newUser();
    await set(user, { 'onboarding.completed': true, 'onboarding.history': 'fresh' });
    await api.call(user, 'POST', '/v1/gyms', { name: 'My gym', equipment: ['barbell'] });
    expect(done(await standing(user))).toEqual(['gym', 'history']);
    const routine = await api.call(user, 'POST', '/v1/routines', { name: 'Push' });
    expect(routine.statusCode).toBe(201);
    expect(done(await standing(user))).toEqual(['gym', 'plan', 'history']);

    const started = await api.call(user, 'POST', '/v1/workouts', { title: 'First' });
    expect(started.statusCode).toBe(201);
    expect((await standing(user)).list_shown).toBe(true);
    const id = (started.json().workout ?? started.json()).id;
    const finished = await api.call(user, 'POST', `/v1/workouts/${id}/finish`, {});
    expect(finished.statusCode).toBeLessThan(300);
    expect(await standing(user)).toMatchObject({ list_shown: false });
    expect(done(await standing(user))).toContain('workout');
  });

  it('asks nothing of someone who already has training here', async () => {
    const user = await api.newUser();
    await api.call(user, 'POST', '/v1/routines', { name: 'Old one' });
    expect(await standing(user)).toMatchObject({ setup_needed: false, list_shown: false });
  });

  it('looks only at the lifter’s own rows', async () => {
    const [other, user] = [await api.newUser(), await api.newUser()];
    await api.call(other, 'POST', '/v1/routines', { name: 'Theirs' });
    expect(await standing(user)).toMatchObject({ setup_needed: true });
  });
});
