import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it, vi } from 'vitest';
import type { CoachProfile, CoachRelationship } from '../../api/types';
import { coachingKeys } from '../../coaching/useCoaching';
import { withheldText } from '../../instance/capabilityText';
import { CAPABILITIES_KEY } from '../../instance/useInstance';
import { CoachPage } from './CoachPage';

vi.mock('../../auth/AuthProvider', () => ({
  useAuth: () => ({ api: {}, user: { id: 'coach' }, setActiveClient: () => undefined }),
}));
vi.mock('../../ui/Notice', () => ({ useNotice: () => ({}), errorMessage: String }));

const PROFILE: CoachProfile = {
  ...{ user_id: 'coach', member_id: 'ABCDEFGH', display_name: 'Coach' },
  ...{ coach: null, clients: 1, coach_mode: true },
};
const CLIENT: CoachRelationship = {
  ...{ id: 'link', status: 'active', initiated_by: 'invite' },
  ...{ created_at: '2026-12-01T10:00:00Z', accepted_at: '2026-12-01T10:00:00Z', ended_at: null },
  coach: { user_id: 'coach', member_id: 'ABCDEFGH', display_name: 'Coach' },
  client: { user_id: 'client', member_id: 'JKLMNPQR', display_name: 'Alex' },
};

function page(granted: boolean, profile: CoachProfile = PROFILE): string {
  const client = new QueryClient();
  client.setQueryData(coachingKeys.profile, profile);
  client.setQueryData(coachingKeys.relationships, { relationships: [CLIENT] });
  client.setQueryData(CAPABILITIES_KEY, {
    mode: 'open',
    capabilities: [{ name: 'coach', granted, source: null, until: null }],
  });
  return renderToStaticMarkup(
    <QueryClientProvider client={client}>
      <MemoryRouter>
        <CoachPage />
      </MemoryRouter>
    </QueryClientProvider>,
  );
}

const TO_COACH = ['Loading clients…', 'Send request', 'Create invite link', 'Manage client'];

describe('Coaching', () => {
  it('is whole for an account that may coach', () => {
    const html = page(true);
    for (const part of [...TO_COACH, 'Alex', 'Unlink']) expect(html).toContain(part);
    expect(html).not.toContain(withheldText('coach'));
  });

  it('keeps the clients of an account that may not, and the way to end a link', () => {
    const html = page(false);
    expect(html).toContain(withheldText('coach'));
    expect(html).toContain('Alex');
    expect(html).toContain('Unlink');
    for (const part of TO_COACH) expect(html).not.toContain(part);
  });

  it('says nothing about it to somebody who does not coach', () => {
    expect(page(false, { ...PROFILE, coach_mode: false })).not.toContain(withheldText('coach'));
  });
});
