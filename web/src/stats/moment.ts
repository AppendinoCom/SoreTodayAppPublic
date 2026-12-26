import { dayString } from '../lib/format';

/** The day a moment fell on where the lifter looks at it, as the history shows it. */
export const dayOf = (iso: string): string => dayString(new Date(iso));
