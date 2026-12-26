import { describe, expect, it } from 'vitest';
import type { WellnessDay } from '../api/types';
import { olderDay, sharedDay } from './sharedDay';
import { knowsStrain, nightGap, NO_NIGHTS, NOT_WORKED_OUT, scoreGap, strainGap } from './trendGaps';

const from = '2026-12-01';
const recorded: WellnessDay = { ...sharedDay, scores: null };
const withoutNight: WellnessDay = { ...recorded, values: { hrv: 60 } };

describe('a score no day has', () => {
  it('is yet to be worked out when the phone recorded the days', () => {
    expect(scoreGap([recorded], from, 'readiness')).toBe(NOT_WORKED_OUT);
    expect(scoreGap([recorded], from, 'sleep')).toBe(NOT_WORKED_OUT);
    const answers = { ...sharedDay.check_in!, bedtime: '22:45', wakeTime: '06:40' };
    const logged = { ...recorded, values: {}, check_in: answers };
    expect(scoreGap([logged], from, 'sleep')).toBe(NOT_WORKED_OUT);
    expect(nightGap([logged], from)).toBe(NOT_WORKED_OUT);
  });

  it('has nothing to be worked out of without a day or a night', () => {
    expect(scoreGap([], from, 'readiness')).toBe('No days in this range');
    expect(scoreGap([recorded], '2026-12-15', 'readiness')).toBe('No days in this range');
    expect(scoreGap([withoutNight], from, 'sleep')).toBe(NO_NIGHTS);
    expect(nightGap([withoutNight], from)).toBe(NO_NIGHTS);
  });

  it('is missing when the phone counted the days and got none', () => {
    const counted = { ...sharedDay, scores: { algorithm: 3 } };
    expect(scoreGap([counted, recorded], from, 'readiness')).toBe('No Readiness in this range');
    expect(scoreGap([counted], from, 'sleep')).toBe('No Sleep score in this range');
  });
});

describe('Strain', () => {
  it('of an older snapshot is not known, whatever was trained', () => {
    expect(knowsStrain([olderDay, recorded], from)).toBe(false);
    expect(knowsStrain([sharedDay], from)).toBe(true);
    expect(knowsStrain([sharedDay], '2026-12-15')).toBe(false);
  });

  it('tells a rest day from one not worked out yet', () => {
    const days = [sharedDay, { ...olderDay, day: '2026-12-10' }];
    const ofDay = strainGap(days, false);
    expect(ofDay('2026-12-10')).toBe('Not worked out yet');
    expect(ofDay('2026-12-11')).toBe('No training this day');
    const ofWeek = strainGap(days, true);
    expect(ofWeek('2026-12-14')).toBe('Not worked out yet');
    expect(ofWeek('2026-12-20')).toBe('No training this week');
  });
});
