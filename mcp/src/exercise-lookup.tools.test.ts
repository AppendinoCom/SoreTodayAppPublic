import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';
import { toolClient, type ToolClient } from './testing/tool-client.js';

let under: ApiUnderTest;
let lifter: ToolClient;

beforeAll(async () => {
  under = await startApiUnderTest();
  lifter = await toolClient(under, (await under.lifter()).writeKey);
});
afterAll(async () => {
  await lifter.close();
  await under.api.close();
});

const namesOf = async (wish: Record<string, unknown>): Promise<string[]> =>
  ((await lifter.call('search_exercises', wish))['exercises'] as { name: string }[]).map(
    ({ name }) => name,
  );

/** What an assistant does with a photo of a machine, once it has said what it sees. */
describe('an exercise for a machine', () => {
  it('is found by the equipment and the muscle, without a name', async () => {
    expect((await namesOf({ equipment: 'leg-press' }))[0]).toBe('Sled 45° Leg Press');
    expect(await namesOf({ equipment: 'pec-deck', muscle: 'Chest' })).toEqual([
      'Machine Seated Fly',
    ]);
    await expect(lifter.call('search_exercises')).rejects.toThrow('Give query');
    await expect(lifter.call('search_exercises', { equipment: 'booty' })).rejects.toThrow('400');
  });

  it('is made when the library has none, logged, and found the next time', async () => {
    expect(await namesOf({ equipment: 'hip-thrust-machine' })).toEqual([]);
    const thrust = {
      name: 'Hip Thrust (Booty Builder)',
      primary_muscles: ['Glutes'],
      secondary_muscles: ['Hamstrings'],
      equipment: ['machine'],
      note: 'Pad on the third hole',
      video_url: 'https://youtu.be/y28L1m1PYUQ',
    };
    const made = await lifter.call('create_exercise', thrust);
    expect(made).toMatchObject({ ...thrust, source: 'own' });
    const { id: workout_id } = await lifter.call('start_workout', { name: 'Hotel' });
    const set = { workout_id, exercise_id: made['id'], weight: 60, reps: 12 };
    expect(await lifter.call('log_set', set)).toMatchObject({ weight: 60, reps: 12 });
    expect(await namesOf({ muscle: 'Glutes', equipment: 'machine' })).toContain(thrust.name);
  });

  it('is refused with a muscle or equipment the app would not count', async () => {
    const odd = { name: 'Odd one' };
    for (const wrong of [
      { primary_muscles: ['Booty'] },
      { secondary_muscles: ['Core'] },
      { equipment: ['Technogym'] },
    ])
      await expect(lifter.call('create_exercise', { ...odd, ...wrong })).rejects.toThrow();
    expect(await namesOf({ query: 'Odd one' })).toEqual([]);
  });
});

describe('a gym from photos', () => {
  it('is saved only with equipment there is, and says what there is not', async () => {
    const gym = { name: 'Hotel', equipment: ['leg-press', 'booty-builder', 'dumbbells'] };
    await expect(lifter.call('save_gym', gym)).rejects.toThrow('booty-builder, dumbbells');
    expect(await lifter.call('list_gyms')).toMatchObject({ gyms: [] });
    const saved = await lifter.call('save_gym', { ...gym, equipment: ['leg-press', 'dumbbell'] });
    expect(saved['equipment']).toEqual(['dumbbell', 'leg-press']);
  });
});
