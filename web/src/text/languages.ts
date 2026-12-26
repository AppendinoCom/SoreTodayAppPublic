/** The languages of the web; the same ones as the app's (app_language.dart). */
export const LANGUAGES = [
  { code: 'en', ownName: 'English' },
  { code: 'de', ownName: 'Deutsch' },
  { code: 'es', ownName: 'Español' },
  { code: 'fr', ownName: 'Français' },
  { code: 'it', ownName: 'Italiano' },
  { code: 'pt', ownName: 'Português (Brasil)' },
  { code: 'pl', ownName: 'Polski' },
  { code: 'cs', ownName: 'Čeština' },
  { code: 'sk', ownName: 'Slovenčina' },
  { code: 'nl', ownName: 'Nederlands' },
  { code: 'tr', ownName: 'Türkçe' },
  { code: 'ru', ownName: 'Русский' },
  { code: 'zh', ownName: '简体中文' },
  { code: 'ja', ownName: '日本語' },
  { code: 'ko', ownName: '한국어' },
  { code: 'hi', ownName: 'हिन्दी' },
] as const;

export type Language = (typeof LANGUAGES)[number]['code'];

/** Chinese in traditional characters is not the web's Chinese. */
const TRADITIONAL = ['Hant', 'TW', 'HK', 'MO'];

const isLanguage = (code: string | null | undefined, offered: readonly Language[]) =>
  offered.find((language) => language === code);

/**
 * The language to show: the one picked here, else the first of the browser's the web speaks, else
 * English.
 */
export function languageOf(
  picked: string | null,
  browser: readonly string[],
  offered: readonly Language[],
): Language {
  const own = isLanguage(picked, offered);
  if (own) return own;
  for (const tag of browser) {
    const parts = tag.split('-');
    if (parts[0] === 'zh' && parts.some((part) => TRADITIONAL.includes(part))) continue;
    const spoken = isLanguage(parts[0], offered);
    if (spoken) return spoken;
  }
  return 'en';
}

/** The language as a tag for the page and for dates and numbers. */
export const tagOf = (language: Language): string =>
  ({ en: 'en-US', pt: 'pt-BR', zh: 'zh-Hans' })[language as string] ?? language;
