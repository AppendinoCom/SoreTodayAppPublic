import {
  hashSecret,
  newSecret,
  sameHash,
  secretPrefix,
  type BearerSecret,
} from '../../plugins/bearer-secrets.js';

/** An API key: a bearer secret that starts with `stk_`. */
export const newKey = (): BearerSecret => newSecret('stk');

export const hashKey = hashSecret;

/** The visible prefix of a key, or null when it is not shaped like one. */
export const prefixOf = (key: string): string | null => secretPrefix('stk', key);

export { sameHash };
