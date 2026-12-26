import tailwindcss from '@tailwindcss/vite';
import react from '@vitejs/plugin-react';
import { defineConfig, loadEnv } from 'vite';
import { openApi } from './scripts/openapi';
import { preloadApp } from './scripts/preload-app';
import { wellKnown } from './scripts/well-known';

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), 'VITE_');
  return {
    plugins: [
      react(),
      tailwindcss(),
      wellKnown(env.VITE_API_BASE_URL),
      openApi(env.VITE_API_BASE_URL),
      preloadApp(),
    ],
    server: { port: 5173 },
    build: { outDir: 'dist', sourcemap: false },
  };
});
