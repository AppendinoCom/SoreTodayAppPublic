import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/csv-export.json' with { type: 'json' };
import { TimeZone } from '../engine/calendar/time-zone.js';
import { readForeignHistory } from '../engine/import/read-history.js';
import type { WeightUnit } from '../engine/loads/lifter-unit.js';
import { csvFiles } from './shared-csv.js';
import { csvNumber, csvRecord } from '../engine/export/csv-format.js';
import type { DistanceUnit } from '../engine/export/workouts-csv.js';

const cases = shared.cases as {
  name: string;
  weightUnit: WeightUnit;
  distanceUnit: DistanceUnit;
  files: Record<string, string[]>;
}[];

describe('the CSV export as the app writes it', () => {
  it.each(cases)('$name', ({ files, ...units }) => {
    expect(csvFiles(shared.backup, units)).toEqual(files);
  });

  it('writes no file without a row', () => {
    const empty = { ...shared.backup, workouts: [], weighIns: [], bodyMeasurements: [] };
    expect(Object.values(csvFiles(empty, { weightUnit: 'kg', distanceUnit: 'km' }))).toEqual([
      null,
      null,
      null,
    ]);
  });

  it.each(cases)('reads back what it wrote: $name', ({ files }) => {
    const text = (files['workouts.csv'] ?? []).map((record) => `${record}\r\n`).join('');
    const history = readForeignHistory('soreToday', text, {
      zone: new TimeZone('Europe/Bratislava'),
      assumedUnit: 'kg',
      maxRows: 100,
    });
    expect(history.skippedRows).toBe(0);
    expect(history.workouts.map(({ sourceId, title }) => [sourceId, title])).toEqual([
      ['w1', 'Upper A'],
      ['w2', 'Cardio'],
      ['w4', 'Push'],
      ['w5', 'Routine “A”'],
    ]);
    const bench = history.workouts[0]?.exercises[0];
    expect(bench?.name).toBe('Bench Press, "paused"');
    expect(bench?.note).toBe('Elbows in, "slow" down\nnext time: 85\nOf the program day');
    expect(bench?.sets.map(({ weightKg }) => Math.round((weightKg ?? 0) * 10) / 10)).toEqual([
      40, 82.5, 83.3, 60, 60,
    ]);
    const run = history.workouts[1]?.exercises[0]?.sets[0];
    expect(run).toMatchObject({ meters: 5000, seconds: 1500, cardio: { hr: 152, incline: 1.5 } });
  });
});

describe('a field', () => {
  it('is quoted where a reader would take it apart', () => {
    expect(csvRecord(['a,b', 'say "hi"', 'two\nlines', '', ' x'])).toBe(
      '"a,b","say ""hi""","two\nlines",," x"\r\n',
    );
  });

  it('holds a number without trailing zeros', () => {
    expect([82.5, 100, 0.125, 1 / 3, -0.0001, null].map((value) => csvNumber(value))).toEqual([
      '82.5',
      '100',
      '0.125',
      '0.333',
      '0',
      '',
    ]);
  });
});
