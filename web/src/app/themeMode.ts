export type Theme = 'light' | 'dark';
export type ThemeMode = Theme | 'system';

export const themeOf = (mode: ThemeMode, system: Theme): Theme =>
  mode === 'system' ? system : mode;

/** The other look, for the button that switches it: back at the computer's look, it follows it. */
export function flipped(shown: Theme, system: Theme): ThemeMode {
  const other = shown === 'light' ? 'dark' : 'light';
  return other === system ? 'system' : other;
}
