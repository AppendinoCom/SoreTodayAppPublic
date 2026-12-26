import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { expect, it, vi } from 'vitest';
import { useRunningWorkout } from './useLiveWorkout';

vi.mock('../auth/AuthProvider', () => ({ useAuth: () => ({ api: {} }) }));

function Running() {
  return <p>{useRunningWorkout() === null ? 'Nothing running' : 'Running'}</p>;
}

it('finds nothing running where nobody trains: on a client’s pages a coach looks at', () => {
  const html = renderToStaticMarkup(
    <QueryClientProvider client={new QueryClient()}>
      <Running />
    </QueryClientProvider>,
  );
  expect(html).toContain('Nothing running');
});
