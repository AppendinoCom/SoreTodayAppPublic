import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from 'react';
import { flipped, themeOf, type Theme, type ThemeMode } from './themeMode';

interface ThemeValue {
  /** What is on the screen. */
  theme: Theme;
  /** What was picked: a look, or the one of the computer. */
  mode: ThemeMode;
  setMode(mode: ThemeMode): void;
  toggle(): void;
}

const ThemeContext = createContext<ThemeValue | null>(null);
const storageKey = 'soretoday.web.theme';
const DARK = '(prefers-color-scheme: dark)';

function storedMode(): ThemeMode {
  const stored = window.localStorage.getItem(storageKey);
  return stored === 'light' || stored === 'dark' ? stored : 'system';
}

/** The look of the computer, followed while the page is open. */
function useSystemTheme(): Theme {
  const [isDark, setDark] = useState(() => window.matchMedia(DARK).matches);
  useEffect(() => {
    const query = window.matchMedia(DARK);
    const follow = () => setDark(query.matches);
    query.addEventListener('change', follow);
    return () => query.removeEventListener('change', follow);
  }, []);
  return isDark ? 'dark' : 'light';
}

export function ThemeProvider({ children }: { children: ReactNode }) {
  const [mode, setMode] = useState<ThemeMode>(storedMode);
  const system = useSystemTheme();
  const theme = themeOf(mode, system);
  useEffect(() => {
    document.documentElement.dataset.theme = theme;
  }, [theme]);
  useEffect(() => window.localStorage.setItem(storageKey, mode), [mode]);
  const value = useMemo<ThemeValue>(
    () => ({ theme, mode, setMode, toggle: () => setMode(flipped(theme, system)) }),
    [theme, mode, system],
  );
  return <ThemeContext.Provider value={value}>{children}</ThemeContext.Provider>;
}

export function useTheme(): ThemeValue {
  const context = useContext(ThemeContext);
  if (!context) throw new Error('useTheme must be used inside ThemeProvider');
  return context;
}
