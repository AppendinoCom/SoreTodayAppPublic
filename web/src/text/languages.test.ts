import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { LANGUAGES, tagOf } from './languages';
import { parse } from './message';
import { findMessages, shapeOf, SOURCES } from './testMessages';

const { messages, unreadable } = findMessages();
const isPrivate = (file: string) => file.startsWith('hosted/');
const keysOf = (own: boolean) =>
  [...messages].filter(([, files]) => [...files].every(isPrivate) === own).map(([key]) => key);

const textOf = (key: string) => key.replace(/^[a-z][a-z ]*\|/, '');

const read = (folder: string, code: string): Record<string, string> =>
  JSON.parse(readFileSync(join(SOURCES, folder, 'languages', `${code}.json`), 'utf8')) as never;

/** Forms a language uses for whole numbers; a rare one may be left to `other`. */
const formsOf = (code: (typeof LANGUAGES)[number]['code']) => {
  const rules = new Intl.PluralRules(tagOf(code));
  return new Set(Array.from({ length: 201 }, (_, count) => rules.select(count)));
};

function faultsOf(key: string, text: string, forms: ReadonlySet<string>): string[] {
  const own = shapeOf(parse(textOf(key)));
  const its = shapeOf(parse(text));
  const counted = new Set(own.plurals.map(({ name }) => name));
  const unknown = [...its.names].filter((name) => !own.names.has(name));
  const lost = [...own.names].filter((name) => !its.names.has(name) && !counted.has(name));
  const branches = [...its.selects].filter(([name, all]) => own.selects.get(name) !== all);
  const plurals = its.plurals.flatMap(({ name, forms: has }) =>
    counted.has(name) && [...forms].every((form) => has.includes(form)) && has.includes('other')
      ? []
      : [name],
  );
  const marks = [...own.marks].sort().join() === [...its.marks].sort().join() ? [] : ['marks'];
  return [
    ...unknown,
    ...lost.filter((name) => !own.selects.has(name)),
    ...branches.map(([name]) => name),
    ...plurals,
    ...marks,
  ].map((what) => `${key} → ${text} (${what})`);
}

it('has every text written out where it is used', () => {
  expect(unreadable).toEqual([]);
  expect(messages.size).toBeGreaterThan(3000);
});

it('has English messages that can be read', () => {
  for (const key of messages.keys()) expect(() => parse(textOf(key)), key).not.toThrow();
});

const others = LANGUAGES.filter(({ code }) => code !== 'en');

describe.each(others)('$ownName', ({ code }) => {
  const parts = [
    { folder: 'text', keys: keysOf(false) },
    // The public copy has no such folder, and needs none.
    ...(keysOf(true).length > 0 ? [{ folder: 'hosted', keys: keysOf(true) }] : []),
  ];

  it.each(parts)('has every text of $folder and none too many', ({ folder, keys }) => {
    expect(Object.keys(read(folder, code)).sort()).toEqual([...keys].sort());
  });

  it.each(parts)('keeps places, forms and marks in $folder', ({ folder }) => {
    const forms = formsOf(code);
    const faults = Object.entries(read(folder, code)).flatMap(([key, text]) =>
      faultsOf(key, text, forms),
    );
    expect(faults).toEqual([]);
  });
});
