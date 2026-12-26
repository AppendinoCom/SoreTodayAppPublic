import { describe, expect, it } from 'vitest';
import { assetsOf, keepShell } from './keptShell';

const page = (...assets: string[]) =>
  `<html>${assets.map((path) => `<script src="${path}"></script>`).join('')}</html>`;
const html = (body: string) => new Response(body, { headers: { 'Content-Type': 'text/html' } });

/** A cache and a server of the test, both by path. */
function shell(files: Record<string, string>, kept: Record<string, string> = {}) {
  const store = new Map(Object.entries(kept));
  const asked: string[] = [];
  const cache = {
    match: (path: string) => Promise.resolve(store.has(path) ? new Response() : undefined),
    put: async (path: string, file: Response) => void store.set(path, await file.text()),
    keys: () => Promise.resolve([...store.keys()].map((path) => ({ url: `http://web${path}` }))),
    delete: (path: string) => Promise.resolve(store.delete(path)),
  } as unknown as Cache;
  const fetch = (path: string) => {
    asked.push(path);
    if (path === '/') return Promise.resolve(html(files['/']!));
    // As the host does: a file it no longer has is answered with the page.
    return Promise.resolve(path in files ? new Response(files[path]) : html(files['/']!));
  };
  return { store, asked, keep: (loaded: string[] = []) => keepShell({ cache, fetch, loaded }) };
}

describe('the files kept for a workout without the server', () => {
  it('reads the files a page asks for, each once', () => {
    const built =
      '<script src="/assets/a.js"></script><link href="/assets/a.css"><link href="/assets/a.css"><link href="/brand-mark.png">';
    expect(assetsOf(built)).toEqual(['/assets/a.js', '/assets/a.css', '/brand-mark.png']);
  });

  it('keeps the page with its files and fonts, and drops those of an older build', async () => {
    const { store, asked, keep } = shell(
      { '/': page('/assets/new.js', '/assets/same.js'), '/assets/new.js': 'n', '/assets/f': 'f' },
      { '/index.html': page('/assets/old.js'), '/assets/old.js': 'o', '/assets/same.js': 's' },
    );
    await keep(['/assets/f']);
    expect([...store.keys()].sort()).toEqual([
      ...['/assets/f', '/assets/new.js', '/assets/same.js', '/index.html'],
    ]);
    expect(store.get('/index.html')).toContain('/assets/new.js');
    expect(asked).not.toContain('/assets/same.js');
  });

  it('keeps the older page when a file of the new one is missing', async () => {
    const old = page('/assets/old.js');
    const { store, keep } = shell(
      { '/': page('/assets/new.js') },
      { '/index.html': old, '/assets/old.js': 'o' },
    );
    await keep();
    expect(store.get('/index.html')).toBe(old);
    expect(store.has('/assets/old.js')).toBe(true);
  });
});
