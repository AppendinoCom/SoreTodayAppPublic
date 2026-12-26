import type { Plugin } from 'vite';

/** The path the app reads to find a link's API: ADR 0004, docs/PUBLIC_LINKS.md. */
export const DISCOVERY_PATH = '/.well-known/soretoday.json';

/** What the app learns from a web origin: where its API answers. */
export function discoveryDocument(apiBaseUrl: string | undefined): string {
  return `${JSON.stringify({ api: (apiBaseUrl ?? '').replace(/\/+$/, '') })}\n`;
}

/**
 * Serves `/.well-known/soretoday.json` in development and writes it into the build, from
 * VITE_API_BASE_URL. A link to `<web>/p/<slug>` then tells the app which server holds the plan.
 */
export function wellKnown(apiBaseUrl: string | undefined): Plugin {
  const body = discoveryDocument(apiBaseUrl);
  return {
    name: 'soretoday-well-known',
    configureServer(server) {
      server.middlewares.use(DISCOVERY_PATH, (_request, response) => {
        response.setHeader('Content-Type', 'application/json');
        response.setHeader('Access-Control-Allow-Origin', '*');
        response.end(body);
      });
    },
    generateBundle() {
      this.emitFile({ type: 'asset', fileName: DISCOVERY_PATH.slice(1), source: body });
    },
  };
}
