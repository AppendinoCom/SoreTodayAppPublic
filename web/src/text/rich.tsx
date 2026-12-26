import { Fragment, type ReactNode } from 'react';
import type { Values } from './message';
import { t } from './text';

type Tags = Record<string, (text: string) => ReactNode>;

const TAG = /<(\w+)>(.*?)<\/\1>/s;

/** The pieces of a filled text: plain ones, and those between a pair of tags. */
function pieces(text: string, tags: Tags): ReactNode[] {
  const found = TAG.exec(text);
  if (!found) return text ? [text] : [];
  const [whole, name = '', inner = ''] = found;
  const after = text.slice(found.index + whole.length);
  return [text.slice(0, found.index), tags[name]?.(inner) ?? inner, ...pieces(after, tags)];
}

/** Stands for a `<` in a value, so that a name with one in it is not read as a tag. */
const HELD = '\u0001';

const hold = (value: Values[string]) =>
  typeof value === 'string' ? value.replaceAll('<', HELD) : value;
const release = (text: string) => text.replaceAll(HELD, '<');

/**
 * A sentence with a link or a stressed word in it, in one piece for the translator:
 * `rich('Open <a>the plan</a> first.', { a: (text) => <Link to="/plan">{text}</Link> })`.
 */
export function rich(text: string, tags: Tags, values: Values = {}): ReactNode {
  const held = Object.fromEntries(
    Object.entries(values).map(([name, value]) => [name, hold(value)]),
  );
  const made = Object.fromEntries(
    Object.entries(tags).map(([name, make]) => [name, (inner: string) => make(release(inner))]),
  );
  return pieces(t(text, held), made).map((piece, index) => (
    <Fragment key={index}>{typeof piece === 'string' ? release(piece) : piece}</Fragment>
  ));
}
