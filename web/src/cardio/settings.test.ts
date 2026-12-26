import { describe, expect, it } from 'vitest';
import { minuteOptions, settingsWith, skippedWith, zonesTyped, zoneTexts } from './settings';
import type { CardioSettings } from './types';

const settings: CardioSettings = {
  goal: 'loseFat',
  focus: 'keepFit',
  weekly_minutes: 150,
  after_lifting: { on: true, minutes: 15, activity: null },
  standalone: { on: true, minutes: 30, activity: 'bike' },
  skipped: [],
  plans_cardio: true,
  heart_zones: null,
  max_heart_rate: null,
  birth_year: null,
  is_default: true,
};

describe('the cardio settings', () => {
  it('offer lengths by the range, with one set between two of them', () => {
    const range = { min: 0, max: 30, step: 10 };
    expect(minuteOptions(range, 20).map(({ label }) => label)).toEqual([
      'None',
      '10 min',
      '20 min',
      '30 min',
    ]);
    expect(minuteOptions(range, 25).map(({ value }) => value)).toEqual([
      '0',
      '10',
      '20',
      '25',
      '30',
    ]);
  });

  it('show a change of one field without losing the others', () => {
    expect(settingsWith(settings, { standalone: { minutes: 45 }, focus: 'tenK' })).toEqual({
      ...settings,
      focus: 'tenK',
      standalone: { on: true, minutes: 45, activity: 'bike' },
    });
  });

  it('keep the activities not done', () => {
    expect(skippedWith(['bike'], 'swim', false)).toEqual(['bike', 'swim']);
    expect(skippedWith(['bike', 'swim'], 'bike', true)).toEqual(['swim']);
  });
});

describe('heart-rate zones', () => {
  it('are four numbers that rise', () => {
    expect(zonesTyped(['120', '140', ' 155 ', '170'])).toEqual({
      state: 'ok',
      bounds: [120, 140, 155, 170],
    });
    expect(zonesTyped(zoneTexts(null))).toEqual({ state: 'unfinished' });
    expect(zonesTyped(['120', '140', '140', '170'])).toEqual({
      state: 'wrong',
      message: 'Zone 4 has to start above zone 3.',
    });
    expect(zonesTyped(['12', '140', '150', '170'])).toHaveProperty('state', 'wrong');
  });
});
