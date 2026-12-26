import { describe, expect, it } from 'vitest';
import { appLinkOf } from './appLink';
import { parseShareLink } from './shareLink';

const slug = 'abcdefgh23';
const page = `https://soretoday.example/p/${slug}`;

describe('a link to a shared plan', () => {
  it('is read with or without its scheme, and without what follows the page', () => {
    const link = { page, slug };
    expect(parseShareLink(` ${page}/?from=mail#top `)).toEqual(link);
    expect(parseShareLink(page.replace('https://', ''))).toEqual(link);
    expect(parseShareLink(`https://gym.example/tracker/p/${slug}`)?.page).toBe(
      `https://gym.example/tracker/p/${slug}`,
    );
  });

  it('may be the link that opens the app', () => {
    expect(parseShareLink(appLinkOf(page))).toEqual({ page, slug });
    expect(parseShareLink(`com.techcloud.soretoday://sign-in?link=${page}`)).toBeNull();
  });

  it('goes over plain http only on this device', () => {
    expect(parseShareLink(`localhost:5173/p/${slug}`)?.page).toBe(
      `http://localhost:5173/p/${slug}`,
    );
    expect(parseShareLink(`http://soretoday.example/p/${slug}`)).toBeNull();
  });

  it('is nothing else', () => {
    const others = ['', 'hello', `${page} and more`, 'https://soretoday.example/p/short'];
    const alike = [`https://soretoday.example/x/${slug}`, `javascript://x/p/${slug}`];
    expect([...others, ...alike].map(parseShareLink)).toEqual(Array(6).fill(null));
  });
});
