import { describe, expect, it } from 'vitest';
import { monthSpan, parseDays, withDays, withoutDays } from './historyDays';

const at = (query: string) => new URLSearchParams(query);

describe('the days of the history', () => {
  it('are read from the address', () => {
    expect(parseDays(at('view=history&from=2026-12-07&to=2026-12-13'))).toEqual({
      from: '2026-12-07',
      to: '2026-12-13',
    });
  });

  it('are left alone when they make no stretch', () => {
    expect(parseDays(at('view=history'))).toBeNull();
    expect(parseDays(at('from=2026-12-07'))).toBeNull();
    expect(parseDays(at('from=2026-12-13&to=2026-12-07'))).toBeNull();
    expect(parseDays(at('from=today&to=today'))).toBeNull();
  });

  it('go away without the rest of the address', () => {
    expect(withoutDays(at('view=history&from=a&to=b&period=1y')).toString()).toBe(
      'view=history&period=1y',
    );
  });

  it('come into the address, a month whole', () => {
    expect(monthSpan('2026-02-01')).toEqual({ from: '2026-02-01', to: '2026-02-28' });
    expect(withDays(at('view=history&from=x'), monthSpan('2026-12-01')).toString()).toBe(
      'view=history&from=2026-12-01&to=2026-12-31',
    );
  });
});
