import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it, vi } from 'vitest';
import { parseAppPrefs } from '../../prefs/appPrefs';
import { OwnSection, type OwnSectionId } from './ProfilePage';
import { SETTINGS_SECTIONS } from './settingsSections';

vi.mock('../../auth/AuthProvider', () => ({
  useAuth: () => ({
    api: { get: () => new Promise(() => undefined) },
    user: { email: 'lifter@example.com', created_at: '2026-12-05T10:00:00Z' },
    activeClient: null,
    signOut: () => undefined,
  }),
}));
vi.mock('../../prefs/PreferencesProvider', () => {
  const raw = { wellnessEnabled: true };
  return {
    usePreferences: () => ({ raw, prefs: parseAppPrefs(raw), update: () => Promise.resolve() }),
  };
});
vi.mock('../../app/ThemeProvider', () => ({
  useTheme: () => ({ theme: 'light', mode: 'system', setMode: () => undefined }),
}));
vi.mock('../../ui/Notice', () => ({
  errorMessage: String,
  useNotice: () => ({ show: () => undefined, error: () => undefined }),
}));

const textOf = (id: OwnSectionId) =>
  renderToStaticMarkup(
    <QueryClientProvider client={new QueryClient()}>
      <MemoryRouter>
        <OwnSection id={id} />
      </MemoryRouter>
    </QueryClientProvider>,
  )
    .replace(/<[^>]+>/g, '\n')
    .replaceAll('&amp;', '&')
    .replaceAll('&#x27;', "'");

// The training profile and the server's data come from the API; the rest is drawn from settings.
const drawn: OwnSectionId[] = ['account', 'body', 'wellness', 'units', 'training', 'gym', 'phone'];

describe('a settings section', () => {
  it.each(drawn)('%s shows every setting the search promises', (id) => {
    const text = textOf(id);
    const { settings } = SETTINGS_SECTIONS.find((section) => section.id === id)!;
    for (const setting of settings) expect(text, `${id}: ${setting}`).toContain(setting);
  });

  it('changes what the account knows of the phone and only names the rest', () => {
    const html = renderToStaticMarkup(<OwnSection id="phone" />);
    expect(html.match(/role="switch"/g)).toHaveLength(4);
    expect(html.match(/Set on the phone/g)).toHaveLength(4);
  });
});
