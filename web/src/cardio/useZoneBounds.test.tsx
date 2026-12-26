import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { JsonValue } from '../api/types';
import { addDays, todayString } from '../lib/format';
import { sharedDay } from '../wellness/sharedDay';
import { cardioSettingsKey } from './useCardio';
import { useZoneBounds } from './useZoneBounds';

const now = vi.hoisted(() => ({
  raw: {} as Record<string, JsonValue>,
  activeClient: null as { id: string } | null,
}));
vi.mock('../auth/AuthProvider', () => ({
  useAuth: () => ({
    api: { get: () => new Promise(() => undefined) },
    activeClient: now.activeClient,
  }),
}));
vi.mock('../prefs/PreferencesProvider', async () => {
  const { parseAppPrefs } = await import('../prefs/appPrefs');
  return { usePreferences: () => ({ raw: now.raw, prefs: parseAppPrefs(now.raw) }) };
});

const Bounds = () => JSON.stringify(useZoneBounds());

/** The bounds with these zones of the lifter's own and the shared day of the phone. */
function boundsWith(own: number[] | null): unknown {
  const client = new QueryClient();
  const today = todayString();
  client.setQueryData(cardioSettingsKey, { heart_zones: own });
  client.setQueryData(['wellness', addDays(today, -13), today, 'heartZones'], {
    days: [sharedDay],
  });
  return JSON.parse(
    renderToStaticMarkup(
      <QueryClientProvider client={client}>
        <Bounds />
      </QueryClientProvider>,
    ),
  );
}

describe('the beats a target is told by', () => {
  beforeEach(() => {
    now.raw = { wellnessEnabled: true };
    now.activeClient = null;
  });

  it("are the lifter's own, else the automatic ones of the phone", () => {
    expect(boundsWith([120, 135, 150, 165])).toEqual([120, 135, 150, 165]);
    expect(boundsWith(null)).toEqual([131, 144, 157, 170]);
  });

  it('are none with no heart rate wanted, as in the app', () => {
    now.raw = { wellnessEnabled: true, heartRateSource: 'none' };
    expect(boundsWith([120, 135, 150, 165])).toBeNull();
    expect(boundsWith(null)).toBeNull();
  });

  it('are only the typed ones with Wellness off, and for a coach', () => {
    now.raw = {};
    expect(boundsWith(null)).toBeNull();
    now.raw = { wellnessEnabled: true };
    now.activeClient = { id: 'client' };
    expect(boundsWith(null)).toBeNull();
    expect(boundsWith([120, 135, 150, 165])).toEqual([120, 135, 150, 165]);
  });
});
