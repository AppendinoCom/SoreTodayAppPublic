import { describe, expect, it } from 'vitest';
import { startMinutes } from './planned.js';
import { defaultPrefs } from './prefs.js';
import { nextSession, type CardioMix } from './week.js';
import { formatZones, parseZones } from './zones.js';

const prefs = defaultPrefs('loseFat');
const mix: CardioMix = {
  easy: 1,
  hard: 1,
  minutes: 90,
  afterLiftingMinutes: 0,
  sessionMinutes: 30,
  weeksBefore: 3,
  isEasyStart: false,
};
const done = (hardDone: number) => ({ easyDone: 0, hardDone, minutesDone: 0, metersDone: 0 });

describe('the next cardio session of a week', () => {
  it('is hard while the week lacks a hard one, of the usual length at most', () => {
    expect(nextSession(prefs, mix, done(0), 90)).toEqual({
      activity: null,
      minutes: 30,
      effort: 'hard',
    });
    expect(nextSession(prefs, mix, done(1), 25)).toMatchObject({ minutes: 25, effort: 'easy' });
  });

  it('is none when too little is left or sessions of their own are off', () => {
    expect(nextSession(prefs, mix, done(0), 15)).toBeNull();
    const off = { ...prefs, standalone: { ...prefs.standalone, on: false } };
    expect(nextSession(off, mix, done(0), 90)).toBeNull();
  });
});

it('starts a plan with a distance alone for about as long as it takes', () => {
  expect(startMinutes({ type: 'run', distanceKm: 10 }, null)).toBe(60);
  expect(startMinutes({ type: 'run', distanceKm: 10 }, 45)).toBe(45);
  expect(startMinutes({ type: 'sport', distanceKm: 10 }, null)).toBe(30);
});

it('reads heart-rate zones only as four rising numbers', () => {
  expect(parseZones('133, 146,159,172')).toEqual([133, 146, 159, 172]);
  expect(formatZones([133, 146, 159, 172])).toBe('133,146,159,172');
  expect(parseZones('133,146,140,172')).toBeNull();
  expect(parseZones('133,146,159')).toBeNull();
  expect(parseZones(null)).toBeNull();
});
