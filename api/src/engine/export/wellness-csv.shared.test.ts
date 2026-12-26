import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/wellness-csv.json' with { type: 'json' };
import { TimeZone } from '../calendar/time-zone.js';
import type { ReadinessPlanView } from '../wellness/readiness-plan.js';
import { joinWellnessDays } from '../wellness/wellness-days.js';
import { wellnessCsv } from './wellness-csv.js';

const updatedAt = '2026-12-15T08:00:00Z';
const zone = new TimeZone('Europe/Bratislava');

/** The shared days with their wall times (of a winter in Bratislava) turned into moments. */
function sharedDays() {
  const text = JSON.stringify(shared.days).replace(/(T\d\d:\d\d:\d\d)"/g, '$1+01:00"');
  const scores = shared.scores as Record<string, Record<string, number>>;
  return (JSON.parse(text) as { day: string; document: Record<string, unknown> }[]).map(
    ({ day, document }) => ({
      day,
      document: { ...document, ...snapshot(scores[day]) },
      updatedAt,
    }),
  );
}

const snapshot = (numbers: Record<string, number> | undefined) =>
  numbers === undefined
    ? {}
    : { scores: { ...numbers, algorithm: 3, strain: { value: numbers['strain'] } } };

describe('wellness.csv as the app writes it', () => {
  it('has one row a day with a value or a check-in, oldest first', () => {
    // The check-in day the phone wrote numbers for has a stored day with them alone.
    const checkInDay = '2026-12-14';
    const days = [
      ...sharedDays(),
      {
        ...{ day: checkInDay, updatedAt },
        document: snapshot((shared.scores as Record<string, Record<string, number>>)[checkInDay]),
      },
    ];
    const answers = Object.entries(shared.answers).map(([day, choice]) => ({
      ...{ day, updatedAt },
      plan: { choice, level: 'lighter', auto: false } as ReadinessPlanView,
    }));
    const checkIns = shared.checkIns.map((checkIn) => ({ ...checkIn, updatedAt }));
    const text = wellnessCsv(joinWellnessDays(days, checkIns, answers), zone);
    expect(text?.replace('\uFEFF', '').split('\r\n').slice(0, -1)).toEqual(shared.records);
  });

  it('is no file without such a day', () => {
    expect(wellnessCsv([], zone)).toBeNull();
    const numbersOnly = [{ day: '2026-12-15', document: { scores: { algorithm: 3 } }, updatedAt }];
    expect(wellnessCsv(joinWellnessDays(numbersOnly, []), zone)).toBeNull();
  });
});
