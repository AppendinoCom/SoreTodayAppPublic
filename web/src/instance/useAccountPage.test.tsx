import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { expect, it, vi } from 'vitest';
import type { AccountCapabilities } from '../api/types';
import { useAccountPage } from './useAccountPage';
import { CAPABILITIES_KEY } from './useInstance';

vi.mock('../auth/AuthProvider', () => ({ useAuth: () => ({ api: {} }) }));
vi.mock('../hosted', () => ({ hostedWeb: { accountPage: { title: 'Account page' } } }));

const Title = () => <>{useAccountPage()?.title ?? 'none'}</>;

function titleOn(mode?: AccountCapabilities['mode']): string {
  const client = new QueryClient();
  if (mode) client.setQueryData(CAPABILITIES_KEY, { mode, capabilities: [] });
  return renderToStaticMarkup(
    <QueryClientProvider client={client}>
      <Title />
    </QueryClientProvider>,
  );
}

it('is there only on a server that decides account by account', () => {
  expect(titleOn('managed')).toBe('Account page');
  expect(titleOn('open')).toBe('none');
  expect(titleOn()).toBe('none');
});
