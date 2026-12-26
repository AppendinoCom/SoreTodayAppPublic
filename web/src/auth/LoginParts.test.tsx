import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it, vi } from 'vitest';

vi.mock('./AuthProvider', () => ({ useAuth: () => ({}) }));

const { CodeForm } = await import('./LoginParts');

const nothing = () => undefined;

describe('CodeForm', () => {
  it('promises only the code: the mail holds no sign-in link', () => {
    const html = renderToStaticMarkup(
      <CodeForm
        email="lifter@example.com"
        code=""
        onCode={nothing}
        busy={false}
        verifying={false}
        onSubmit={nothing}
        onBack={nothing}
        onResend={nothing}
      />,
    );
    expect(html).toContain('We sent a one-time code to');
    expect(html).toContain('lifter@example.com');
    expect(html).not.toContain('sign-in link');
  });
});
