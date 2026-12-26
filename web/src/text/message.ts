/**
 * The messages of the web are written as in the app's ARB files: `{name}`,
 * `{count, plural, one{1 set} other{{count} sets}}` and `{kind, select, week{Week} other{Cycle}}`.
 */

export type Values = Record<string, string | number | null | undefined>;

export type Part =
  | string
  | { name: string; kind: 'value' }
  | { name: string; kind: 'plural' | 'select'; branches: Map<string, Part[]> };

const PLACE = /\{\s*(\w+)\s*(?:\}|,\s*(plural|select)\s*,)/y;
const BRANCH = /\s*(=\d+|\w+)\s*\{/y;
const CLOSE = /\s*\}/y;

const matchAt = (pattern: RegExp, text: string, at: number) => {
  pattern.lastIndex = at;
  return pattern.exec(text);
};

/** Reads up to the end, or to the brace that closes a branch. */
function read(text: string, from: number, isBranch: boolean): { parts: Part[]; end: number } {
  const parts: Part[] = [];
  let at = from;
  let plain = at;
  const flush = () => {
    if (at > plain) parts.push(text.slice(plain, at));
  };
  for (; at < text.length;) {
    if (text[at] === '}' && isBranch) {
      flush();
      return { parts, end: at + 1 };
    }
    if (text[at] !== '{') {
      at += 1;
      continue;
    }
    flush();
    const { part, end } = readPlace(text, at);
    parts.push(part);
    at = plain = end;
  }
  if (isBranch) throw new Error(`A } is missing in "${text}"`);
  flush();
  return { parts, end: at };
}

function readPlace(text: string, from: number): { part: Part; end: number } {
  const open = matchAt(PLACE, text, from);
  const name = open?.[1];
  if (!open || !name) throw new Error(`Not a placeholder in "${text}" at ${from}`);
  let at = from + open[0].length;
  if (!open[2]) return { part: { name, kind: 'value' }, end: at };
  const branches = new Map<string, Part[]>();
  for (let next = matchAt(BRANCH, text, at); next; next = matchAt(BRANCH, text, at)) {
    const { parts, end } = read(text, at + next[0].length, true);
    branches.set(next[1] ?? '', parts);
    at = end;
  }
  const close = matchAt(CLOSE, text, at);
  if (!close) throw new Error(`No end of ${name} in "${text}"`);
  const kind = open[2] as 'plural' | 'select';
  return { part: { name, kind, branches }, end: at + close[0].length };
}

const PARSED = new Map<string, Part[]>();

export function parse(message: string): Part[] {
  const known = PARSED.get(message);
  if (known) return known;
  const { parts } = read(message, 0, false);
  PARSED.set(message, parts);
  return parts;
}

function branchOf(part: Exclude<Part, string>, value: Values[string], rules: Intl.PluralRules) {
  if (part.kind === 'value') return [];
  const { branches } = part;
  const chosen =
    part.kind === 'select'
      ? branches.get(String(value))
      : (branches.get(`=${value}`) ?? branches.get(rules.select(Number(value))));
  return chosen ?? branches.get('other') ?? [];
}

/** The message with its values in place; the number of a plural is written as the language does. */
export function fill(
  parts: readonly Part[],
  values: Values,
  rules: Intl.PluralRules,
  counted?: string,
): string {
  return parts
    .map((part) => {
      if (typeof part === 'string') return part;
      const value = values[part.name];
      if (part.kind === 'value') {
        if (value === null || value === undefined) return '';
        const isCount = part.name === counted && typeof value === 'number';
        return isCount ? value.toLocaleString(rules.resolvedOptions().locale) : String(value);
      }
      const inside = part.kind === 'plural' ? part.name : counted;
      return fill(branchOf(part, value, rules), values, rules, inside);
    })
    .join('');
}
