import type { Plugin } from 'vite';

/** A built file as Rollup hands it over, with what matters here. */
export interface BuiltChunk {
  type: 'chunk' | 'asset';
  isEntry?: boolean;
  imports?: readonly string[];
  dynamicImports?: readonly string[];
}

/** The scripts the entry asks for as soon as it runs, by its own `import()` of the app. */
export function scriptsOfApp(files: Readonly<Record<string, BuiltChunk>>): string[] {
  const found = new Set<string>();
  const add = (name: string) => {
    if (found.has(name)) return;
    found.add(name);
    files[name]?.imports?.forEach(add);
  };
  const entries = Object.values(files).filter(({ isEntry }) => isEntry);
  entries
    .flatMap(({ dynamicImports = [] }) => dynamicImports)
    .filter((name) => /(^|\/)App-[^/]*\.js$/.test(name))
    .forEach(add);
  return [...found];
}

/**
 * The entry loads the language and then the app. Naming the app's scripts in the page lets the
 * browser fetch them at once, and the kept page of a workout finds them there
 * (`src/live/kept/keptShell.ts`).
 */
export function preloadApp(): Plugin {
  return {
    name: 'soretoday-preload-app',
    transformIndexHtml: {
      order: 'post',
      handler: (html, { bundle }) =>
        scriptsOfApp((bundle ?? {}) as Record<string, BuiltChunk>)
          .filter((name) => !html.includes(`/${name}`))
          .map((name) => ({
            tag: 'link',
            attrs: { rel: 'modulepreload', crossorigin: true, href: `/${name}` },
            injectTo: 'head' as const,
          })),
    },
  };
}
