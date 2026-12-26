import { locale } from './text';

/** English lists have no comma before the last "and", as in the app. */
const tag = () => (locale().startsWith('en') ? 'en-GB' : locale());

/** `sets, reps and rest`, the way the language of the page joins them. */
export const andList = (items: readonly string[]): string =>
  new Intl.ListFormat(tag(), { type: 'conjunction' }).format(items);

/** `3, 4 or 5`. */
export const orList = (items: readonly string[]): string =>
  new Intl.ListFormat(tag(), { type: 'disjunction' }).format(items);
