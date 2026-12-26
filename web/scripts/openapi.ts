import { readFileSync } from 'node:fs';
import type { Plugin } from 'vite';

/** Where the document of the API is on this site: for the Developer page and for any tool. */
export const OPENAPI_PATH = '/openapi.json';

/** The generated document of the API, small, and with the address its calls go to. */
export function openApiDocument(source: string, apiBaseUrl: string | undefined): string {
  const document = JSON.parse(source) as Record<string, unknown>;
  const url = (apiBaseUrl ?? '').replace(/\/+$/, '');
  return JSON.stringify({ ...document, ...(url !== '' && { servers: [{ url }] }) });
}

/** Serves `/openapi.json` in development and writes it into the build. */
export function openApi(apiBaseUrl: string | undefined): Plugin {
  const file = new URL('../../api/openapi/openapi.json', import.meta.url);
  const body = () => openApiDocument(readFileSync(file, 'utf8'), apiBaseUrl);
  return {
    name: 'soretoday-openapi',
    configureServer(server) {
      server.middlewares.use(OPENAPI_PATH, (_request, response) => {
        response.setHeader('Content-Type', 'application/json');
        response.setHeader('Access-Control-Allow-Origin', '*');
        response.end(body());
      });
    },
    generateBundle() {
      this.emitFile({ type: 'asset', fileName: OPENAPI_PATH.slice(1), source: body() });
    },
  };
}
