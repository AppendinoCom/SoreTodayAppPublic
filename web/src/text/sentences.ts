import type { Phrase } from './text';

/**
 * Reads the finished English sentences of the server, which speaks English to every client, and
 * says them in the language of the page. A sentence no phrase fits stays as it came.
 */

/** What a place holds: how it looks in English, and how the page writes what was found there. */
export interface PlaceReader {
  /** A pattern without groups of its own. */
  pattern: string;
  say?: (found: string) => string | number;
}

export type PlaceReaders = Readonly<Record<string, PlaceReader>>;

const PLACE = /\{(\w+)\}/g;
const ANYTHING: PlaceReader = { pattern: '.+?' };

const escaped = (text: string): string => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

/** One of these texts, the longest first, so that none is taken for the start of another. */
export const oneOf = (texts: readonly string[]): string =>
  texts.length === 0
    ? '.+?'
    : [...texts]
        .sort((a, b) => b.length - a.length)
        .map(escaped)
        .join('|');

interface Read {
  phrase: Phrase;
  places: string[];
  pattern: RegExp;
}

function readerOf(phrase: Phrase, readers: PlaceReaders): Read {
  const places: string[] = [];
  // Every second part is the name of a place.
  const pattern = phrase.english
    .split(PLACE)
    .map((part, index) => {
      if (index % 2 === 0) return escaped(part);
      places.push(part);
      return `(${(readers[part] ?? ANYTHING).pattern})`;
    })
    .join('');
  return { phrase, places, pattern: new RegExp(`^${pattern}$`) };
}

/** Says an English sentence in the language of the page, by the first of `phrases` it fits. */
export function sentenceReader(
  phrases: readonly Phrase[],
  readers: PlaceReaders = {},
): (sentence: string) => string {
  const all = phrases.map((phrase) => readerOf(phrase, readers));
  return (sentence) => {
    for (const { phrase, places, pattern } of all) {
      const found = pattern.exec(sentence);
      if (!found) continue;
      const values = places.map((place, index) => {
        const text = found[index + 1] ?? '';
        return [place, readers[place]?.say?.(text) ?? text] as const;
      });
      return phrase.say(Object.fromEntries(values));
    }
    return sentence;
  };
}
