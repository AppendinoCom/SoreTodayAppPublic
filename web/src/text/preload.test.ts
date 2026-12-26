import { expect, it } from 'vitest';
import { scriptsOfApp } from '../../scripts/preload-app';

it('names the scripts of the app, not those of a language', () => {
  const files = {
    'assets/index-1.js': {
      type: 'chunk' as const,
      isEntry: true,
      imports: ['assets/shared-1.js'],
      dynamicImports: ['assets/App-1.js', 'assets/de-1.js'],
    },
    'assets/App-1.js': { type: 'chunk' as const, imports: ['assets/react-1.js'] },
    'assets/react-1.js': { type: 'chunk' as const, imports: [] },
    'assets/de-1.js': { type: 'chunk' as const, imports: [] },
  };
  expect(scriptsOfApp(files)).toEqual(['assets/App-1.js', 'assets/react-1.js']);
});

it('has nothing to name in development', () => {
  expect(scriptsOfApp({})).toEqual([]);
});
