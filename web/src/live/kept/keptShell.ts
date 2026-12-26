/**
 * The files of the web itself, kept for the page of a workout in progress: with them and the
 * service worker (`public/sw.js`) the page opens again in a gym without a signal. Other pages are
 * never served from here.
 */

const SHELL = 'soretoday-shell';
const PAGE = '/index.html';

const BUILT = '/assets/';

/** The files a built page asks for: its scripts, styles and the mark of the brand. */
export const assetsOf = (html: string): string[] => [
  ...new Set(
    [...html.matchAll(/(?:src|href)="(\/(?:assets\/|brand-)[^"]+)"/g)].map((match) => match[1]!),
  ),
];

const isPage = (answer: Response): boolean =>
  answer.headers.get('Content-Type')?.includes('text/html') ?? false;

interface ShellDeps {
  cache: Pick<Cache, 'match' | 'put' | 'keys' | 'delete'>;
  fetch: (path: string) => Promise<Response>;
  /** What this page has loaded besides: the fonts named by its styles. */
  loaded: readonly string[];
}

/** Keeps the files of the current build. The page goes last, so it never names a missing one. */
export async function keepShell({ cache, fetch, loaded }: ShellDeps): Promise<void> {
  const page = await fetch('/');
  if (!page.ok) return;
  const html = await page.text();
  const wanted = [...new Set([...assetsOf(html), ...loaded])];
  for (const path of wanted) {
    // A built file has its content in its name, so it never changes.
    if (path.startsWith(BUILT) && (await cache.match(path))) continue;
    const file = await fetch(path);
    // A host of one page answers a file it no longer has with that page.
    if (file.ok && !isPage(file)) await cache.put(path, file);
    else if (assetsOf(html).includes(path) || path.endsWith('.js')) return;
  }
  await cache.put(PAGE, new Response(html, { headers: { 'Content-Type': 'text/html' } }));
  for (const { url } of await cache.keys()) {
    const { pathname } = new URL(url);
    if (pathname !== PAGE && !wanted.includes(pathname)) await cache.delete(pathname);
  }
}

const loadedAssets = (): string[] =>
  performance
    .getEntriesByType('resource')
    .map(({ name }) => new URL(name))
    .filter(({ origin, pathname }) => origin === location.origin && pathname.startsWith(BUILT))
    .map(({ pathname }) => pathname);

/** Makes this browser able to open the page of a workout without the server. */
export async function prepareShell(): Promise<void> {
  // The development server has no built files to keep.
  if (!import.meta.env.PROD || !('serviceWorker' in navigator) || !('caches' in window)) return;
  try {
    await navigator.serviceWorker.register('/sw.js');
    await keepShell({
      cache: await caches.open(SHELL),
      fetch: (path) => fetch(path, path === '/' ? { cache: 'no-cache' } : {}),
      loaded: loadedAssets(),
    });
  } catch {
    // Private windows and full disks: the workout is trained as before, with a connection.
  }
}
