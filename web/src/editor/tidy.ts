/** Texts a lifter types; ids and codes are not touched. */
const TEXT_KEYS = new Set([
  'name',
  'shortDescription',
  'description',
  'version',
  'label',
  'note',
  'restNote',
  'reps',
  'technique',
  'rom',
  'tempo',
]);

/**
 * A plan with the spaces around its typed texts taken off, week patches included. It runs once,
 * when the plan is saved: trimming while the lifter types would eat the space before the next word.
 */
export function tidyTexts<T>(value: T): T {
  if (Array.isArray(value)) return value.map(tidyTexts) as T;
  if (value === null || typeof value !== 'object') return value;
  return Object.fromEntries(
    Object.entries(value).map(([key, item]) => [
      key,
      typeof item === 'string' && TEXT_KEYS.has(key) ? item.trim() : tidyTexts<unknown>(item),
    ]),
  ) as T;
}
