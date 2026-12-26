import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/wellness-trends.json';
import { clockSpread, trendOf } from './trends';

/** The app writes these cases (app/test/domain/wellness/wellness_trends_shared_test.dart). */
const values = Object.entries(shared.values).map(([day, value]) => ({ day, value }));

describe('the trends of the web and the app', () => {
  it.each(shared.spans)('has the same marks and figures over $days days', (span) => {
    const trend = trendOf(values, shared.on, span.days);
    expect(trend.from).toBe(span.from);
    expect(trend.stats).toEqual({
      ...span.stats,
      average: expect.closeTo(span.stats.average, 9),
    });
    expect(trend.marks).toEqual(
      span.points.map((point) => ({ ...point, value: expect.closeTo(point.value, 9) })),
    );
  });

  it('has nothing to show without a value', () => {
    const { none } = shared;
    expect(trendOf([], shared.on, none.days)).toEqual({
      from: none.from,
      marks: none.points,
      stats: null,
    });
  });

  it.each(shared.clocks)('strays as far from the usual time: $name', ({ minutes, spread }) => {
    expect(clockSpread(minutes)).toBe(spread);
  });
});
