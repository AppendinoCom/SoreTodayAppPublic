import { createElement } from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it } from 'vitest';
import type { Workout } from '../../api/types';
import { HistoryCard, historyColumns, type HistoryEntry } from './HistoryRows';

const entry = (
  [work_sets, volume, cardio_meters]: [number, number, number],
  isCardio = false,
): HistoryEntry => ({
  title: 'Workout',
  position: null,
  easyWeek: null,
  records: 0,
  isCardio,
  workout: {
    id: 'w1',
    status: 'completed',
    started_at: '2026-12-19T07:00:00.000Z',
    completed_at: '2026-12-19T08:02:00.000Z',
    totals: { work_sets, volume, cardio_meters },
    exercises: [],
  } as unknown as Workout,
});
const run = entry([1, 0, 11240], true);
const mixed = entry([13, 5000, 2000]);
const lifting = entry([12, 5000, 0]);
const metric = { weight: 'kg', distance: 'km' } as const;

const card = (of: HistoryEntry, units: Parameters<typeof HistoryCard>[0]['units'] = metric) =>
  renderToStaticMarkup(
    createElement(MemoryRouter, null, createElement(HistoryCard, { entry: of, units })),
  );
const cells = (of: HistoryEntry) =>
  Object.fromEntries(historyColumns(metric, [run, of]).map(({ key, cell }) => [key, cell(of)]));

describe('a workout in the history', () => {
  it('that is only cardio says how far, not how many sets', () => {
    expect(card(run)).toContain('11.24 km');
    expect(card(run)).not.toContain('1 set');
    expect(card(run, { weight: 'lb', distance: 'mi' })).toContain('6.98 mi');
    expect(card(entry([1, 0, 400], true))).toContain('0.4 km');
    expect(cells(run)).toMatchObject({ sets: '—', volume: '—', distance: '11.24 km' });
  });

  it('with lifting keeps its sets, and adds the distance if there is one', () => {
    expect(card(mixed)).toContain('13 sets');
    expect(card(mixed)).toContain('2 km');
    expect(card(lifting)).not.toContain('km');
    expect(cells(lifting)).toMatchObject({ sets: 12, distance: '—' });
  });

  it('has the columns for a distance and for records only in a list with some', () => {
    const keysOf = (list: HistoryEntry[]) => historyColumns(metric, list).map(({ key }) => key);
    expect(keysOf([lifting])).not.toContain('distance');
    expect(keysOf([lifting])).not.toContain('records');
    expect(keysOf([lifting, run, { ...mixed, records: 2 }])).toEqual(
      expect.arrayContaining(['distance', 'records']),
    );
  });

  it('says how many records it set and that its week was an easy one', () => {
    const eased = card({
      ...lifting,
      position: 'Cycle 1 · Week 4',
      easyWeek: 'deload',
      records: 1,
    });
    expect(eased).toContain('Deload');
    expect(eased).toContain('1 record');
    expect(card(lifting)).not.toContain('record');
  });
});
