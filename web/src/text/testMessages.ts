import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import ts from 'typescript';
import type { Part } from './message';

/** Reads the messages out of the sources, for the tests of the languages. */

export const SOURCES = fileURLToPath(new URL('..', import.meta.url));

export interface Found {
  /** Each message by its key (`where|text` for `tc`), with the files it is in. */
  messages: Map<string, Set<string>>;
  /** Calls whose text is not written out, so no language could have it. */
  unreadable: string[];
}

const isText = (name: string) =>
  /\.tsx?$/.test(name) && !/\.test\.|^test[A-Z]/.test(name) && !name.endsWith('.d.ts');

function filesIn(folder: string): string[] {
  return readdirSync(folder).flatMap((name) => {
    const path = join(folder, name);
    if (statSync(path).isDirectory()) return filesIn(path);
    return isText(name) ? [path] : [];
  });
}

/** The texts an argument may be: one, or those of `a ? 'x' : 'y'`. */
function literals(node: ts.Expression | undefined): string[] | null {
  if (!node) return null;
  if (ts.isStringLiteralLike(node)) return [node.text];
  if (ts.isParenthesizedExpression(node)) return literals(node.expression);
  if (!ts.isConditionalExpression(node)) return null;
  const yes = literals(node.whenTrue);
  const no = literals(node.whenFalse);
  return yes && no && [...yes, ...no];
}

const calledName = (node: ts.Node): string | null =>
  ts.isCallExpression(node) && ts.isIdentifier(node.expression) ? node.expression.text : null;

export function findMessages(): Found {
  const found: Found = { messages: new Map(), unreadable: [] };
  const add = (key: string, file: string) => {
    const files = found.messages.get(key) ?? new Set();
    found.messages.set(key, files.add(file));
  };
  // The layer itself passes texts on.
  const layer = ['text/text.ts', 'text/rich.tsx'];
  for (const path of filesIn(SOURCES)) {
    const file = relative(SOURCES, path);
    if (layer.includes(file)) continue;
    const kind = path.endsWith('x') ? ts.ScriptKind.TSX : ts.ScriptKind.TS;
    const source = ts.createSourceFile(
      path,
      readFileSync(path, 'utf8'),
      ts.ScriptTarget.Latest,
      true,
      kind,
    );
    const visit = (node: ts.Node): void => {
      const name = calledName(node);
      if (name === 't' || name === 'rich' || name === 'tc' || name === 'phrase') {
        const [first, second] = (node as ts.CallExpression).arguments;
        const where = name === 'tc' ? literals(first) : [''];
        const texts = literals(name === 'tc' ? second : first);
        if (where && texts)
          texts.forEach((text) => add(name === 'tc' ? `${where[0]}|${text}` : text, file));
        else found.unreadable.push(`${file}: ${node.getText().slice(0, 80)}`);
      }
      ts.forEachChild(node, visit);
    };
    visit(source);
  }
  return found;
}

/** What a translation must keep of a message: its places, its branches, its marks. */
export function shapeOf(parts: readonly Part[]) {
  const shape = {
    names: new Set<string>(),
    selects: new Map<string, string>(),
    plurals: [] as { name: string; forms: string[] }[],
    marks: new Set<string>(),
  };
  const visit = (part: Part): void => {
    if (typeof part === 'string') {
      for (const [mark] of part.matchAll(/<\/?\w+>/g)) shape.marks.add(mark);
      return;
    }
    shape.names.add(part.name);
    if (part.kind === 'value') return;
    const forms = [...part.branches.keys()];
    if (part.kind === 'select') shape.selects.set(part.name, forms.sort().join(' '));
    else shape.plurals.push({ name: part.name, forms });
    for (const inside of part.branches.values()) inside.forEach(visit);
  };
  parts.forEach(visit);
  return shape;
}
