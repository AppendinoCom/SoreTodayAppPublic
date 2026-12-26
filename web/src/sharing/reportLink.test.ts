import { describe, expect, it } from 'vitest';
import { reportLinkOf } from './reportLink';

describe('reportLinkOf', () => {
  it('writes to us with the link of the plan in the body', () => {
    const mail = new URL(reportLinkOf('https://web.example.com/p/f5zjj9xqt3'));
    expect(mail.protocol).toBe('mailto:');
    expect(mail.pathname).toBe('contact@soretoday.app');
    expect(mail.searchParams.get('subject')).toBe('Report a shared plan');
    expect(mail.searchParams.get('body')).toContain('https://web.example.com/p/f5zjj9xqt3');
  });
});
