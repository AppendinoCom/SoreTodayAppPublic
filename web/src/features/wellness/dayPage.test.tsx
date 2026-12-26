import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { afterAll, beforeAll, describe, expect, it, vi } from 'vitest';
import type { WellnessDay } from '../../api/types';
import { addDays } from '../../lib/format';
import { sharedDay } from '../../wellness/sharedDay';
import { DayView } from './day/DayView';

const raw = { wellnessEnabled: true, dailyCheckIn: true };
vi.mock('../../auth/AuthProvider', () => ({
  useAuth: () => ({ api: { get: () => new Promise(() => undefined) }, activeClient: null }),
}));
vi.mock('../../prefs/PreferencesProvider', async () => {
  const { parseAppPrefs } = await import('../../prefs/appPrefs');
  return {
    settingsQueryKey: ['settings'],
    usePreferences: () => ({ raw, prefs: parseAppPrefs(raw), update: () => undefined }),
  };
});
vi.mock('../../ui/Notice', () => ({ useNotice: () => ({ error: () => undefined }) }));

/** Three days after the last day the phone sent. */
const TODAY = '2026-12-17';
beforeAll(() => {
  vi.useFakeTimers();
  vi.setSystemTime(new Date(2026, 11, 17, 8));
});
afterAll(() => vi.useRealTimers());

const answeredToday: WellnessDay = {
  ...{ day: TODAY, values: {}, scores: null, updated_at: '' },
  check_in: { soreness: 5, rested: 1, stress: 4, answeredAt: '2026-12-17T07:00:00.000Z' },
};

/** The sections of the page in their order, each with its text. */
function sections(address: string, days: WellnessDay[]): string[] {
  const client = new QueryClient();
  client.setQueryData(['wellness', addDays(TODAY, -13), TODAY, 'all'], { days });
  const markup = renderToStaticMarkup(
    <QueryClientProvider client={client}>
      <MemoryRouter initialEntries={[address]}>
        <DayView />
      </MemoryRouter>
    </QueryClientProvider>,
  );
  const text = markup.replace(/<h2/g, '\n<h2').replace(/<[^>]+>/g, ' ');
  return text
    .replace(/&#x27;/g, "'")
    .split('\n')
    .map((part) => part.replace(/\s+/g, ' ').trim());
}
const starting = (parts: string[], title: string) => parts.filter((part) => part.startsWith(title));

describe('Wellness before the phone sends today', () => {
  it("has the older day's own check-in, and today's apart over it", () => {
    const parts = sections('/wellness', [sharedDay]);
    const [todays] = starting(parts, "Today's check-in");
    expect(todays).toContain('How do you feel this morning?');
    expect(todays).toMatch(/These numbers are from Monday, December 14\./);
    const [ofDay] = starting(parts, 'Check-in');
    expect(ofDay).toContain('Soreness 2');
    expect(ofDay).not.toContain('this morning');
    expect(parts.indexOf(todays!)).toBeLessThan(parts.indexOf(ofDay!));
  });

  it('says what an answer of today waits for, not the older day', () => {
    const parts = sections('/wellness', [answeredToday, sharedDay]);
    const [todays] = starting(parts, "Today's check-in");
    expect(todays).toContain('Soreness 5');
    expect(todays).toContain('Your phone works out Readiness from this check-in');
    expect(parts.join(' ').match(/works out Readiness from this check-in/g)).toHaveLength(1);
  });

  it("speaks of the older day's check-in only when that day has one", () => {
    const unscored = { ...sharedDay, scores: null };
    const answered = sections('/wellness', [unscored]);
    expect(answered.join(' ')).toContain('Your phone works out Readiness from this check-in');
    expect(starting(answered, 'Check-in')[0]).toContain('Soreness 2');

    const silent = sections('/wellness', [{ ...unscored, check_in: null }]);
    expect(silent.join(' ')).not.toContain('from this check-in');
    expect(starting(silent, 'Check-in')[0]).toContain('How did you feel on Monday morning?');
    expect(silent.join(' ')).not.toMatch(/No check-in yet today|Soreness/);
  });

  it('leaves today out of a day that was picked', () => {
    const parts = sections(`/wellness?day=${sharedDay.day}`, [answeredToday, sharedDay]);
    expect(starting(parts, "Today's check-in")).toEqual([]);
    expect(starting(parts, 'Check-in')[0]).toContain('Soreness 2');
  });
});
