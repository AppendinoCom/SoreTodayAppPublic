import { renderToStaticMarkup } from 'react-dom/server';
import { expect, it } from 'vitest';
import { OpeningError } from './OpeningError';

it('stands on a page of its own, in the frame of the login page', () => {
  const html = renderToStaticMarkup(
    <OpeningError error={new TypeError('Failed to fetch')} onRetry={() => undefined} />,
  );
  expect(html).toContain('<main class="flex min-h-screen items-center justify-center');
  expect(html).toContain('role="alert"');
  expect(html).toContain('Sore Today did not open</h1>');
  expect(html).toContain('The server could not be reached.');
  expect(html).toContain('Try again');
  expect(html).not.toContain('Exit client view');
});

it('lets a coach out of the view of a client the server does not open', () => {
  const html = renderToStaticMarkup(
    <OpeningError
      error={new Error('Managing clients needs a plan')}
      onRetry={() => undefined}
      onLeaveClient={() => undefined}
    />,
  );
  expect(html).toContain('Managing clients needs a plan');
  expect(html).toContain('Exit client view');
});
