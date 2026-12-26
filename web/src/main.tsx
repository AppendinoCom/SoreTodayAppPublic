import '@fontsource-variable/geist';
import '@fontsource-variable/geist-mono';
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import './styles.css';
import { loadExerciseNames } from './catalog/shownExercises';
import { loadPlanTexts } from './text/planTexts';
import { loadLanguage } from './text/text';

const root = document.getElementById('root');
if (!root) throw new Error('Missing #root element');

/** The language first: the modules of the app read their texts as they are loaded. */
async function start(page: HTMLElement) {
  await loadLanguage();
  await Promise.all([loadExerciseNames(), loadPlanTexts()]);
  const { App } = await import('./app/App');
  createRoot(page).render(
    <StrictMode>
      <App />
    </StrictMode>,
  );
}

void start(root);
