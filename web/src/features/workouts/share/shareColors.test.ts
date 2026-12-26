import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { SHARE_COLORS } from './shareColors';

const css = readFileSync(new URL('../../../styles.css', import.meta.url), 'utf8');
const kebab = (name: string) => name.replace(/[A-Z]/g, (letter) => `-${letter.toLowerCase()}`);

/** The tokens of a theme; a test of their own holds them to the app's palette. */
function tokens(selector: string): Map<string, string> {
  const from = css.indexOf(`${selector} {`);
  const body = css.slice(from, css.indexOf('}', from));
  return new Map([...body.matchAll(/--([\w-]+):\s*([^;]+);/g)].map((m) => [m[1]!, m[2]!]));
}

describe('the colours of a shared image', () => {
  it.each([
    ['light', ':root'],
    ['dark', "[data-theme='dark']"],
  ] as const)('are those of the %s theme', (theme, selector) => {
    const known = tokens(selector);
    for (const [name, color] of Object.entries(SHARE_COLORS[theme]))
      expect(known.get(kebab(name)), name).toBe(color);
  });
});
