import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { TimeZone } from '../../../engine/calendar/time-zone.js';
import { isOldAppExport, readOldAppExport } from '../../../engine/import/old-app/old-app-export.js';

type Json = Record<string, unknown>;

const { cases } = JSON.parse(
  readFileSync(new URL('../../../../../fixtures/old-app-export.json', import.meta.url), 'utf8'),
) as { cases: { name: string; export: Json; expected: Json }[] };

const zone = new TimeZone('Europe/Bratislava');

const read = (json: unknown) => {
  if (!isOldAppExport(json)) throw new Error('not an export');
  return readOldAppExport(json, zone);
};

describe('an export of the old app, the same as in the app', () => {
  it.each(cases)('$name', ({ export: json, expected }) => {
    const { skipped, ...history } = read(json);
    expect(skipped).toBe(0);
    const { program, ...others } = expected as { program: Json };
    // The app writes the version of the document as well; the API's rows go without it.
    expect(history).toEqual({ ...others, program: { ...program, schema: undefined } });
  });
});

describe('an export the app would not take', () => {
  const day = { week: 'Week 1', day: 'Day 1: A', setType: 'working', setIndex: 0, weight: 50 };
  const { program } = cases[0]!.export;

  it('is told by its program', () => {
    expect(isOldAppExport({ program_name: 'P', weeks: {} })).toBe(false);
    expect(isOldAppExport({ program: { name: 'P', days: [] } })).toBe(false);
    expect(isOldAppExport({ program: null })).toBe(false);
  });

  it('leaves out what has no date and reads a time without a zone by the lifter’s clock', () => {
    const history = read({
      program,
      logs: { Press: [{ ...day, date: '2026-01-05T10:00:00' }, day, { ...day, date: 'soon' }] },
      exerciseNotes: { Press: [{ text: 'When?' }, { text: 'Good', date: '2026-07-05' }] },
    });
    expect(history.workouts.map(({ startedAt }) => startedAt)).toEqual([
      '2026-01-05T09:00:00.000Z',
    ]);
    expect(history.notes.map(({ createdAt }) => createdAt)).toEqual(['2026-07-04T22:00:00.000Z']);
    expect(history.skipped).toBe(3);
  });
});
