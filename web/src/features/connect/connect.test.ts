import { describe, expect, it } from 'vitest';
import { chatInstruction } from './chatInstruction';
import { clientGuides, cursorLink } from './clients';

const URL_ = 'https://mcp.example.com/mcp';

describe('the guides of the assistants', () => {
  it('lead every assistant to the sign-in and never to a key', () => {
    for (const guide of clientGuides(URL_)) {
      const text = JSON.stringify(guide);
      expect(guide.steps.join(' '), guide.label).toMatch(/Sign in to Sore Today/);
      expect(text, guide.label).not.toMatch(/bearer|stk_|authorization/i);
    }
  });

  it('put the address where it is set up by text', () => {
    const byText = clientGuides(URL_).filter((guide) => guide.code);
    expect(byText.map(({ id }) => id)).toEqual([
      'claudeCode',
      'codex',
      'gemini',
      'cursor',
      'other',
    ]);
    for (const { code } of byText) expect(code?.text).toContain(URL_);
  });

  it('fill the server in for Cursor', () => {
    const link = new URL(cursorLink(URL_));
    expect(link.searchParams.get('name')).toBe('soretoday');
    expect(JSON.parse(atob(link.searchParams.get('config') ?? ''))).toEqual({ url: URL_ });
  });
});

describe('the text to paste into a chat', () => {
  const text = chatInstruction(URL_);

  it('has the address, every assistant and the word that there is no key', () => {
    expect(text).toContain(`Server address: ${URL_}`);
    for (const { label } of clientGuides(URL_)) expect(text).toContain(`${label}`);
    expect(text).toContain('never ask me for one');
    expect(text).not.toContain('cursor://');
  });

  it('is short enough for any message box', () => {
    expect(text.length).toBeLessThan(6000);
  });
});
