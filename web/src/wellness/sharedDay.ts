import shared from '../../../fixtures/wellness-snapshot.json';
import type { WellnessDay, WellnessScores } from '../api/types';

/** For tests: the shared case of a whole day (`fixtures/wellness-snapshot.json`) as the API gives it. */
export const sharedDay: WellnessDay = {
  day: '2026-12-14',
  values: {
    sleep: {
      start: '2026-12-13T22:05:00.000Z',
      end: '2026-12-14T05:15:00.000Z',
      asleepMinutes: 402,
      inBedMinutes: 430,
      awakenings: 1,
      hasStages: true,
      deepMinutes: 58,
      remMinutes: 84,
      lightMinutes: 260,
      awakeMinutes: 28,
      source: 'Apple Watch',
    },
    hrv: 58.5,
    hrvKind: 'sdnn',
    nightHr: 53.4,
    dayHr: 68,
    steps: 7200,
  },
  scores: { ...(shared as WellnessScores), at: '2026-12-14T11:05:00.000Z' },
  check_in: { soreness: 2, rested: 3, stress: 3, answeredAt: '2026-12-14T06:30:00.000Z' },
  updated_at: '2026-12-14T11:05:00.000Z',
};

/** The same day from an app of before the details: the scores alone. */
export const olderDay: WellnessDay = {
  ...sharedDay,
  scores: {
    algorithm: 2,
    sleep: 81,
    sleepNeeded: 506,
    readiness: 54,
    readinessBand: 'moderate',
    bodySignalsOff: true,
  },
};
