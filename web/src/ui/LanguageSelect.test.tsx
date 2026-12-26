import { expect, it } from 'vitest';
import { languageOptions } from './LanguageSelect';

it('offers only the languages the web has, by their own names', () => {
  expect(languageOptions(['sk', 'en', 'ja'])).toEqual([
    { value: 'en', label: 'English' },
    { value: 'sk', label: 'Slovenčina' },
    { value: 'ja', label: '日本語' },
  ]);
});
