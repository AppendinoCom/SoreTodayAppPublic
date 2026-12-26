import { Bell } from 'lucide-react';
import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';
import { SettingsRow, SwitchRow } from './SettingsKit';

const buttons = (html: string) => html.match(/<button/g)?.length ?? 0;

describe('SwitchRow', () => {
  it('holds the switch as its only button, never a button inside a button', () => {
    const html = renderToStaticMarkup(
      <SwitchRow icon={Bell} title="Wellness" checked onChange={() => undefined} />,
    );
    expect(buttons(html)).toBe(1);
    expect(html).toContain('role="switch"');
    expect(html).toContain('aria-checked="true"');
  });
});

describe('SettingsRow', () => {
  it('is a button with a chevron when it does something', () => {
    const html = renderToStaticMarkup(
      <SettingsRow icon={Bell} title="Sync" onClick={() => undefined} />,
    );
    expect(buttons(html)).toBe(1);
  });

  it('is plain text when it does nothing', () => {
    expect(buttons(renderToStaticMarkup(<SettingsRow icon={Bell} title="Sync" />))).toBe(0);
  });
});
