import { describe, expect, it } from 'vitest';
import type { Gym, GymNow } from '../api/types';
import { gymNowName, lacksText, onlyTodayText, todayOptions } from './gymNow';

const gym = (id: string, name: string): Gym => ({
  ...{ id, name, equipment: [], items: [], position: 0, note: null, weights: null },
  updated_at: '2026-12-22T08:00:00Z',
});
const gyms = [gym('city', 'City Gym'), gym('home', 'Home')];
const now = (over: Partial<GymNow>): GymNow => ({
  gym: { id: 'city', name: 'City Gym', items: [], weights: null },
  ...{ usual_gym_id: 'city', only_today: false, travel: null },
  ...over,
});
const hotel = { id: 'travel:hotel', name: 'Hotel gym', items: [], weights: null };

describe('the gym trained at now', () => {
  it('is only named on an ordinary day', () => {
    expect(onlyTodayText(now({}), gyms)).toBeNull();
    expect(gymNowName(now({}))).toBe('City Gym');
    expect(gymNowName(now({ gym: null, usual_gym_id: null }))).toBe('No gym');
  });

  it('says what it is today and what it will be tomorrow', () => {
    const away = now({ gym: hotel, only_today: true, travel: 'hotel' });
    expect(onlyTodayText(away, gyms)).toBe(
      'Today you train at Hotel gym. Tomorrow it is City Gym again.',
    );
    expect(gymNowName(away)).toBe('Hotel gym · today');
  });

  it('says so when there is no gym today or tomorrow', () => {
    expect(onlyTodayText(now({ gym: null, only_today: true }), gyms)).toBe(
      'Today you train without a gym. Tomorrow it is City Gym again.',
    );
    expect(onlyTodayText(now({ usual_gym_id: null, only_today: true }), gyms)).toBe(
      'Today you train at City Gym. Tomorrow it is no gym again.',
    );
  });
});

describe('where the lifter can train today', () => {
  const travel = [{ id: 'hotel', name: 'Hotel gym' }];

  it('offers every gym of theirs, none and one for a day away, all for today only', () => {
    const { own, away } = todayOptions(now({}), gyms, travel);
    expect(own.map(({ label, here }) => [label, here])).toEqual([
      ['City Gym (usual)', true],
      ['Home', false],
      ['No gym', false],
    ]);
    expect(own.map(({ choice }) => choice)).toEqual([
      { gym_id: 'city', only_today: true },
      { gym_id: 'home', only_today: true },
      { gym_id: null, only_today: true },
    ]);
    expect(away).toEqual([{ label: 'Hotel gym', choice: { travel: 'hotel' }, here: false }]);
  });

  it('ticks only the gym of the day away', () => {
    const { own, away } = todayOptions(
      now({ gym: hotel, only_today: true, travel: 'hotel' }),
      gyms,
      travel,
    );
    expect(own.some(({ here }) => here)).toBe(false);
    expect(away[0]!.here).toBe(true);
  });
});

it('says what a gym lacks for an exercise', () => {
  expect(lacksText('Home', ['bench', 'squat-rack'])).toBe('Home has no bench, squat rack.');
});
