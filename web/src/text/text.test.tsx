import { renderToStaticMarkup } from 'react-dom/server';
import { afterEach, describe, expect, it } from 'vitest';
import { countOfSets } from './counts';
import { LANGUAGES, languageOf } from './languages';
import { andList, orList } from './lists';
import { rich } from './rich';
import { asStart, inSentence, setLanguage, t, tc } from './text';

afterEach(() => setLanguage('en', {}));

describe('languageOf', () => {
  const all = LANGUAGES.map(({ code }) => code);

  it('takes the picked language before those of the browser', () => {
    expect(languageOf('sk', ['de-DE', 'en'], all)).toBe('sk');
  });
  it('takes the first language of the browser the web speaks', () => {
    expect(languageOf(null, ['sv-SE', 'pt-PT', 'en-GB'], all)).toBe('pt');
    expect(languageOf(null, ['en-GB', 'de'], all)).toBe('en');
  });
  it('stays in English without a language it speaks', () => {
    expect(languageOf(null, ['sv', 'fi'], all)).toBe('en');
    expect(languageOf('de', ['de'], ['en'])).toBe('en');
  });
  it('does not take traditional Chinese for simplified', () => {
    expect(languageOf(null, ['zh-TW', 'ja'], all)).toBe('ja');
    expect(languageOf(null, ['zh-Hans-CN'], all)).toBe('zh');
  });
});

describe('t', () => {
  it('is the English text itself without a language', () => {
    expect(t('Save')).toBe('Save');
    expect(t('{name} removed', { name: 'Squat' })).toBe('Squat removed');
  });
  it('is English where the language lacks the text', () => {
    setLanguage('de', { Save: 'Speichern' });
    expect(t('Save')).toBe('Speichern');
    expect(t('Cancel')).toBe('Cancel');
  });
  it('tells a word with two meanings apart', () => {
    setLanguage('de', { 'body|Back': 'Rücken', Back: 'Zurück' });
    expect(tc('body', 'Back')).toBe('Rücken');
    expect(t('Back')).toBe('Zurück');
  });
  it('takes the plural forms of the language', () => {
    const key = '{count, plural, one{{count} set} other{{count} sets}}';
    setLanguage('sk', {
      [key]: '{count, plural, one{{count} séria} few{{count} série} other{{count} sérií}}',
    });
    expect([1, 3, 5].map(countOfSets)).toEqual(['1 séria', '3 série', '5 sérií']);
  });
  it('writes the number of a plural as the language does, but no other number', () => {
    expect(countOfSets(1248)).toBe('1,248 sets');
    expect(t('Since {year}', { year: 2026 })).toBe('Since 2026');
  });
  it('takes an exact number before a form, and a branch by its name', () => {
    const text =
      '{count, plural, =0{None} one{One} other{{count}}} {unit, select, Cycle{run} other{cycle}}';
    expect(t(text, { count: 0, unit: 'Cycle' })).toBe('None run');
    expect(t(text, { count: 1, unit: 'Week' })).toBe('One cycle');
  });
});

describe('words inside a sentence', () => {
  it('are lower case, but for German nouns', () => {
    expect(inSentence('Bench Press')).toBe('bench press');
    setLanguage('de', {});
    expect(inSentence('Rücken')).toBe('Rücken');
    expect(asStart('über')).toBe('Über');
  });
  it('are listed without a comma before the last one', () => {
    expect(andList(['sets', 'reps', 'rest'])).toBe('sets, reps and rest');
    expect(orList(['3', '4'])).toBe('3 or 4');
  });
});

describe('rich', () => {
  const bold = { a: (text: string) => <b>{text}</b> };

  it('puts what it is given around the marked words', () => {
    expect(renderToStaticMarkup(rich('Open <a>{name}</a> first.', bold, { name: 'Legs' }))).toBe(
      'Open <b>Legs</b> first.',
    );
  });
  it('does not read a name as a mark', () => {
    expect(renderToStaticMarkup(rich('<a>{name}</a>', bold, { name: '</a>x' }))).toBe(
      '<b>&lt;/a&gt;x</b>',
    );
  });
});
