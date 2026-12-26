import { describe, expect, it } from 'vitest';
import { cardioLogRequest, metersOf, type CardioLogForm } from './cardioLog';
import { detailsChange, detailsForm, detailsOf, detailsText, doneText, paceText } from './details';
import type { CardioActivity } from './types';
import { TEST_CATALOGUE } from './testCatalogue';

const activity = (id: string, over: Partial<CardioActivity> = {}): CardioActivity => ({
  ...TEST_CATALOGUE.activities.find((known) => known.id === id)!,
  ...over,
});
const run = activity('run', { metrics: ['elevation', 'heartRate', 'incline'] });
const swim = activity('swim', { metrics: ['poolLength', 'laps'], pace_style: 'per100m' });

describe('the details of a session', () => {
  it('are read by what the activity has, rounded as in the app', () => {
    const form = { elev: '12.6', hr: '150', incline: '1,5', kcal: '400' };
    expect(detailsOf(form, run)).toEqual({ details: { elev: 13, hr: 150, incline: 1.5 } });
    expect(detailsOf({ pool: '25', stroke: 'mixed' }, swim)).toEqual({
      details: { pool: 25, stroke: 'mixed' },
    });
    expect(detailsOf({ stroke: 'mixed' }, run)).toEqual({ details: {} });
  });

  it('name the field that cannot be read', () => {
    expect(detailsOf({ hr: '400' }, run)).toEqual({
      error: 'Avg heart rate is between 20 and 250.',
    });
    expect(detailsOf({ incline: 'steep' }, run)).toHaveProperty('error');
  });

  it('take off what was emptied and leave alone what was never there', () => {
    const had = detailsForm({ hr: 150, elev: 12, zones: [1, 2, 3, 4, 5] });
    expect(had).toEqual({ hr: '150', elev: '12' });
    expect(detailsChange({ hr: 155 }, run, had)).toEqual({ hr: 155, elev: null });
  });

  it('read in the order the activity asks for them', () => {
    expect(detailsText({ hr: 150, elev: 1200, incline: 1.5 }, run)).toEqual([
      '1,200 m up',
      '150 bpm',
      '1.5 % incline',
    ]);
    expect(detailsText({ laps: 40, stroke: 'freestyle' }, swim)).toEqual([
      '40 lengths',
      'Freestyle',
    ]);
    expect(detailsText(null, run)).toEqual([]);
  });
});

describe('what was done', () => {
  it('has the pace the activity is measured by, in the unit of the lifter', () => {
    expect(paceText(300, 'perDistance', 'km')).toBe('5:00 /km');
    expect(paceText(300, 'perDistance', 'mi')).toBe('8:03 /mi');
    expect(paceText(240, 'per500m', 'km')).toBe('2:00 /500 m');
    expect(paceText(1200, 'per100m', 'mi')).toBe('2:00 /100 m');
    expect(paceText(120, 'speed', 'km')).toBe('30 km/h');
    expect(paceText(300, 'none', 'km')).toBeNull();
  });

  it('leaves out what was not measured', () => {
    expect(doneText({ seconds: 1500, meters: 5000 }, 'perDistance', 'km')).toEqual([
      '5 km',
      '25:00',
      '5:00 /km',
    ]);
    expect(doneText({ seconds: 600, meters: 0 }, 'perDistance', 'km')).toEqual(['10:00']);
  });
});

describe('logging a finished session', () => {
  const now = new Date('2026-12-09T12:00:00Z');
  const form: CardioLogForm = {
    ...{ activity: 'run', name: '', startedAt: '2026-12-08T07:00', time: '30', distance: '5' },
    details: { hr: '150' },
  };
  const send = (change: Partial<CardioLogForm>, by = run, unit: 'km' | 'mi' = 'km') =>
    cardioLogRequest({ ...form, ...change }, by, unit, now);

  it('sends seconds and metres', () => {
    expect(send({})).toEqual({
      session: {
        activity: 'run',
        started_at: new Date('2026-12-08T07:00').toISOString(),
        seconds: 1800,
        meters: 5000,
        details: { hr: 150 },
      },
    });
    expect(send({ distance: '1' }, run, 'mi')).toMatchObject({ session: { meters: 1609.34 } });
    expect(send({ activity: 'swim', distance: '1500', details: {} }, swim)).toMatchObject({
      session: { meters: 1500 },
    });
    expect(metersOf('', 'km')).toBeNull();
  });

  it('says what is missing', () => {
    expect(send({ time: '' })).toEqual({ error: 'Enter how long it took.' });
    expect(send({ startedAt: '' })).toEqual({ error: 'Pick when it started.' });
    expect(send({ distance: 'far' })).toEqual({ error: 'The distance is a number.' });
    expect(send({ activity: 'other' }, activity('other'))).toEqual({ error: 'Name the activity.' });
    expect(send({ startedAt: '2026-12-10T07:00' })).toEqual({
      error: 'A finished session ends before now.',
    });
  });
});
