/* global self, caches, fetch, Response, URL, setTimeout */
/*
 * Opens the page of a workout in progress when the server cannot be reached, from the files that
 * page has kept (src/live/kept/keptShell.ts). It does nothing for the rest of the web, and the
 * network always goes first.
 */
const SHELL = 'soretoday-shell';
const PAGE = '/index.html';
/** How long a weak signal is waited for before the kept page is shown. */
const PATIENCE_MS = 4000;

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

const kept = async (path) => (await caches.open(SHELL)).match(path);
const patience = () => new Promise((resolve) => setTimeout(resolve, PATIENCE_MS));

async function workoutPage(request) {
  const copy = await kept(PAGE);
  if (!copy) return fetch(request);
  const fresh = fetch(request).catch(() => undefined);
  const answer = await Promise.race([fresh, patience()]);
  return answer && answer.ok ? answer : copy;
}

self.addEventListener('fetch', (event) => {
  const { request } = event;
  const { origin, pathname } = new URL(request.url);
  if (request.method !== 'GET' || origin !== self.location.origin) return;
  if (request.mode === 'navigate' && pathname.startsWith('/workout/'))
    event.respondWith(workoutPage(request));
  else if (pathname.startsWith('/assets/'))
    event.respondWith(kept(pathname).then((copy) => copy ?? fetch(request)));
  else if (pathname.startsWith('/brand-'))
    event.respondWith(fetch(request).catch(async () => (await kept(pathname)) ?? Response.error()));
});
