/** The engine speaks camelCase, the API snake_case: the same value with its keys rewritten. */

type SnakeKey<Key extends string> = Key extends `${infer First}${infer Rest}`
  ? First extends Lowercase<First>
    ? `${First}${SnakeKey<Rest>}`
    : `_${Lowercase<First>}${SnakeKey<Rest>}`
  : Key;

export type Snake<Value> = Value extends readonly [infer A, infer B]
  ? [Snake<A>, Snake<B>]
  : Value extends readonly (infer Item)[]
    ? Snake<Item>[]
    : Value extends object
      ? { [Key in keyof Value as Key extends string ? SnakeKey<Key> : Key]: Snake<Value[Key]> }
      : Value;

const snakeKey = (key: string): string =>
  key.replace(/[A-Z]/g, (letter) => `_${letter.toLowerCase()}`);

function convert(value: unknown): unknown {
  if (Array.isArray(value)) return value.map(convert);
  if (typeof value !== 'object' || value === null) return value;
  return Object.fromEntries(
    Object.entries(value).map(([key, inner]) => [snakeKey(key), convert(inner)]),
  );
}

/** Plain data only: the keys are names of fields, never data (a muscle, an id). */
export const snake = <Value>(value: Value): Snake<Value> => convert(value) as Snake<Value>;
