import { LANGUAGES, languageOf, tagOf, type Language } from './languages';
import { fill, parse, type Values } from './message';

/**
 * Every text of the web goes through `t`: the English text is the key, so English needs no file of
 * its own, and the other languages are files by that key (`languages/de.json`), each loaded alone.
 * The language is known before any other module of the web is loaded (main.tsx), so `t` may also be
 * called for a constant. Another language loads the page again.
 */

type Texts = Readonly<Record<string, string>>;

const STORAGE_KEY = 'soretoday.web.language';

/** The files of each language: the web's, and those of a part of its own beside it. */
const FILES = import.meta.glob<Texts>(['./languages/*.json', '../*/languages/*.json'], {
  import: 'default',
});

const filesOf = (language: Language) =>
  Object.entries(FILES).filter(([path]) => path.endsWith(`/${language}.json`));

/** The languages to choose from: English and those with a file. */
export const OFFERED: readonly Language[] = LANGUAGES.map(({ code }) => code).filter(
  (code) => code === 'en' || filesOf(code).length > 0,
);

let current: Language = 'en';
let texts: Texts = {};
let rules = new Intl.PluralRules('en-US');

/** The text in the language of the page; in English where the language lacks it. */
export function t(text: string, values: Values = {}): string {
  return fill(parse(texts[text] ?? text), values, rules);
}

/** The same for a word that means two things: `where` tells them apart to the translator. */
export function tc(where: string, text: string, values: Values = {}): string {
  return fill(parse(texts[`${where}|${text}`] ?? text), values, rules);
}

/** A text the server may send, to be known again and said in the language of the page. */
export interface Phrase {
  readonly english: string;
  say(values?: Values): string;
}

/** The text as a phrase; `text` is written out here for the translators, as with `t`. */
export const phrase = (text: string): Phrase => ({
  english: text,
  say: (values) => t(text, values),
});

/** The language of the page. */
export const language = (): Language => current;

/** The language as a tag, for `Intl`. */
export const locale = (): string => tagOf(current);

/** A label inside a sentence: lower case, but for German, whose nouns keep their capital. */
export const inSentence = (label: string): string =>
  current === 'de' ? label : label.toLocaleLowerCase(locale());

/** A label at the start of a sentence. */
export const asStart = (text: string): string =>
  text.charAt(0).toLocaleUpperCase(locale()) + text.slice(1);

/** Puts a language in place with its texts. */
export function setLanguage(next: Language, its: Texts): void {
  current = next;
  texts = its;
  rules = new Intl.PluralRules(locale());
}

/** The language picked in this browser; `null` follows the browser. */
export function pickedLanguage(): Language | null {
  try {
    const stored = window.localStorage.getItem(STORAGE_KEY);
    return OFFERED.find((code) => code === stored) ?? null;
  } catch {
    // A browser may keep its storage shut; the page has to open all the same.
    return null;
  }
}

/** Loads the language of the page. Without its file the page is in English. */
export async function loadLanguage(): Promise<void> {
  const next = languageOf(pickedLanguage(), window.navigator.languages, OFFERED);
  try {
    const files = await Promise.all(filesOf(next).map(([, load]) => load()));
    setLanguage(next, Object.assign({}, ...files) as Texts);
  } catch {
    setLanguage('en', {});
  }
  document.documentElement.lang = locale();
}

/** Keeps the choice and shows the page in it. */
export function pickLanguage(next: Language | null): void {
  if (next === null) window.localStorage.removeItem(STORAGE_KEY);
  else window.localStorage.setItem(STORAGE_KEY, next);
  window.location.reload();
}
