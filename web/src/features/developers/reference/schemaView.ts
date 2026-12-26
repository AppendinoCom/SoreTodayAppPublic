import type { Schema, Schemas } from './openapi';

/** A schema as the reference shows it: a table of its fields, and an example written out. */

export interface FieldRow {
  /** `sets[].weight`: the way to the field from the top of the document. */
  path: string;
  type: string;
  isRequired: boolean;
  description: string | null;
}

const MAX_FIELD_DEPTH = 2;
const MAX_EXAMPLE_DEPTH = 6;
const MAX_ENUM_WORDS = 8;

const nameOf = (ref: string): string => ref.split('/').at(-1) ?? ref;

/** The schema behind a reference, or itself; the description beside a reference wins. */
function resolved(schema: Schema, schemas: Schemas): Schema {
  if (schema.$ref === undefined) return schema;
  const target = schemas[nameOf(schema.$ref)] ?? {};
  return { ...target, ...schema, $ref: undefined };
}

const optionsOf = (schema: Schema): Schema[] => schema.anyOf ?? schema.oneOf ?? [];
const isNull = (schema: Schema): boolean => schema.type === 'null';

/** The one real option of "this or null", and otherwise the schema as it is. */
function withoutNull(schema: Schema, schemas: Schemas): Schema {
  const options = optionsOf(schema).filter((option) => !isNull(option));
  return options.length === 1 && options[0] ? resolved(options[0], schemas) : schema;
}

export function typeText(schema: Schema, schemas: Schemas): string {
  const plain = resolved(schema, schemas);
  const options = optionsOf(plain);
  if (options.length > 0)
    return [...new Set(options.map((option) => typeText(option, schemas)))].join(' | ');
  if (plain.enum) {
    const words = plain.enum.slice(0, MAX_ENUM_WORDS).map(String).join(' | ');
    return plain.enum.length > MAX_ENUM_WORDS ? `${words} | …` : words;
  }
  if (plain.const !== undefined) return String(plain.const);
  if (Array.isArray(plain.type)) return plain.type.join(' | ');
  if (plain.type === 'array') {
    const item = plain.items ? typeText(plain.items, schemas) : 'any';
    return item.includes(' | ') ? `(${item})[]` : `${item}[]`;
  }
  return plain.format ?? plain.type ?? 'any';
}

/** The object whose fields go one level deeper, and how its path reads. */
function inside(schema: Schema, schemas: Schemas): { object: Schema; suffix: string } | null {
  const plain = withoutNull(resolved(schema, schemas), schemas);
  if (plain.properties) return { object: plain, suffix: '' };
  if (plain.type !== 'array' || !plain.items) return null;
  const item = withoutNull(resolved(plain.items, schemas), schemas);
  return item.properties ? { object: item, suffix: '[]' } : null;
}

export function fieldRows(schema: Schema, schemas: Schemas, prefix = '', depth = 0): FieldRow[] {
  const top = inside(schema, schemas);
  if (top === null) return [];
  const required = new Set(top.object.required);
  return Object.entries(top.object.properties ?? {}).flatMap(([name, field]) => {
    const path = `${prefix}${name}`;
    const below = inside(field, schemas);
    const row = {
      path,
      type: typeText(field, schemas),
      isRequired: required.has(name),
      description: resolved(field, schemas).description ?? null,
    };
    if (below === null || depth >= MAX_FIELD_DEPTH) return [row];
    return [row, ...fieldRows(below.object, schemas, `${path}${below.suffix}.`, depth + 1)];
  });
}

const BY_FORMAT: Record<string, unknown> = {
  date: '2026-12-05',
  'date-time': '2026-12-05T08:00:00Z',
  uuid: '3f0c9a52-7a8e-4c55-9d0e-5b1f6f0f2c11',
  email: 'you@example.com',
  uri: 'https://example.com',
};

function scalar(schema: Schema): unknown {
  const type = Array.isArray(schema.type) ? schema.type[0] : schema.type;
  if (type === 'integer' || type === 'number') {
    const least = schema.minimum ?? schema.exclusiveMinimum ?? 0;
    return Math.max(1, least);
  }
  if (type === 'boolean') return true;
  if (type === 'null') return null;
  return (schema.format && BY_FORMAT[schema.format]) ?? 'string';
}

const given = (schema: Schema): unknown =>
  schema.example ?? schema.examples?.[0] ?? schema.const ?? schema.default ?? schema.enum?.[0];

/** Which fields an example has: all of an answer; of a request what it needs, or the first two. */
function exampleFields(schema: Schema, isRequest: boolean): [string, Schema][] {
  const all = Object.entries(schema.properties ?? {});
  if (!isRequest) return all;
  const needed = all.filter(([name]) => schema.required?.includes(name));
  return needed.length > 0 ? needed : all.slice(0, 2);
}

/** A value of the schema: its own example where it has one, else a plain value of the type. */
export function exampleOf(
  schema: Schema,
  schemas: Schemas,
  isRequest = false,
  above: readonly string[] = [],
): unknown {
  const plain = withoutNull(resolved(schema, schemas), schemas);
  const ref = schema.$ref ? nameOf(schema.$ref) : null;
  if ((ref !== null && above.includes(ref)) || above.length > MAX_EXAMPLE_DEPTH) return {};
  const path = [...above, ref ?? ''];
  const known = given(plain);
  if (known !== undefined && known !== null) return known;
  const option = optionsOf(plain).find((one) => !isNull(one));
  if (option) return exampleOf(option, schemas, isRequest, path);
  if (plain.properties)
    return Object.fromEntries(
      exampleFields(plain, isRequest).map(([name, field]) => [
        name,
        exampleOf(field, schemas, isRequest, path),
      ]),
    );
  if (plain.type === 'array')
    return plain.items ? [exampleOf(plain.items, schemas, isRequest, path)] : [];
  if (plain.type === 'object') return {};
  return scalar(plain);
}
