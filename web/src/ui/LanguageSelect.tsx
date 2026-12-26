import { Languages } from 'lucide-react';
import { LANGUAGES, type Language } from '../text/languages';
import { language, OFFERED, pickedLanguage, pickLanguage, t } from '../text/text';
import { cn } from './cn';
import { SettingsRow } from './SettingsKit';

const BROWSER = '';

/** Each language by its own name, so that somebody who reads no other one finds it. */
export const languageOptions = (offered: readonly Language[]) =>
  LANGUAGES.filter(({ code }) => offered.includes(code)).map(({ code, ownName }) => ({
    value: code,
    label: ownName,
  }));

/** Picks the language of the web in this browser; nothing where there is only one. */
export function LanguageSelect({
  className,
  hasBrowser = false,
}: {
  className?: string;
  /** Offers to follow the browser; else the language on the screen is the one chosen. */
  hasBrowser?: boolean;
}) {
  if (OFFERED.length < 2) return null;
  const picked = pickedLanguage() ?? (hasBrowser ? BROWSER : language());
  return (
    <select
      className={cn('field w-auto', className)}
      aria-label={t('Language')}
      value={picked}
      onChange={({ target }) => pickLanguage(OFFERED.find((code) => code === target.value) ?? null)}
    >
      {hasBrowser && <option value={BROWSER}>{t('Same as browser')}</option>}
      {languageOptions(OFFERED).map(({ value, label }) => (
        <option key={value} value={value} lang={value}>
          {label}
        </option>
      ))}
    </select>
  );
}

/** The same as a row of the settings. */
export function LanguageRow() {
  if (OFFERED.length < 2) return null;
  return (
    <SettingsRow
      icon={Languages}
      tone="bl"
      title={t('Language')}
      subtitle={t('In this browser. The app on your phone has its own.')}
      trailing={<LanguageSelect hasBrowser className="max-w-[46%]" />}
    />
  );
}
