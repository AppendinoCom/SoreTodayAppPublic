import { describe, expect, it } from 'vitest';
import type { WellnessDay } from '../api/types';
import { automaticZonesOf } from './heartZones';
import { olderDay, sharedDay } from './sharedDay';

const today: WellnessDay = { ...olderDay, day: '2026-12-15' };

describe('the automatic heart-rate zones', () => {
  it('are the ones of the latest day the phone sent them with', () => {
    expect(automaticZonesOf([sharedDay])).toEqual({ lowers: [131, 144, 157, 170], isRough: false });
    expect(automaticZonesOf([today, sharedDay])?.lowers[0]).toBe(131);
  });

  it('are none from an older app, or without numbers of the phone', () => {
    expect(automaticZonesOf([])).toBeNull();
    expect(automaticZonesOf([olderDay, { ...olderDay, scores: null }])).toBeNull();
  });

  it('say when they are from the maximum alone, and are none when they make no sense', () => {
    const zones = (lowers: number[], from: string): WellnessDay => ({
      ...sharedDay,
      scores: { ...sharedDay.scores!, heartZones: { lowers, from } },
    });
    expect(automaticZonesOf([zones([110, 128, 146, 165], 'maximum')])?.isRough).toBe(true);
    expect(automaticZonesOf([zones([110, 128, 146], 'reserve')])).toBeNull();
    expect(automaticZonesOf([zones([110, 128, 128, 165], 'reserve')])).toBeNull();
  });
});
