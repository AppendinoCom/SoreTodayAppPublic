import type { AnyIcon } from '../../ui/drawnIcon';
import { t } from '../../text/text';

/** In the order they are listed before anything is typed. */
export const PALETTE_GROUPS = [
  'Actions',
  'Go to',
  'Programs',
  'Routines',
  'Recent workouts',
  'Exercises',
  'Clients',
  'Settings',
] as const;

export type PaletteGroup = (typeof PALETTE_GROUPS)[number];

/** The groups as they are headed. */
export const PALETTE_GROUP_LABEL: Record<PaletteGroup, string> = {
  Actions: t('Actions'),
  'Go to': t('Go to'),
  Programs: t('Programs'),
  Routines: t('Routines'),
  'Recent workouts': t('Recent workouts'),
  Exercises: t('Exercises'),
  Clients: t('Clients'),
  Settings: t('Settings'),
};

export interface PaletteItem {
  id: string;
  group: PaletteGroup;
  label: string;
  /** Quiet text at the end of the row: a date, "active". */
  hint?: string | undefined;
  /** More words that find it. */
  keywords?: string | undefined;
  /** The lifter used it lately: first among equal matches. */
  recent?: boolean;
  icon: AnyIcon;
  run: () => void;
}

export interface PaletteSection {
  group: PaletteGroup;
  items: PaletteItem[];
}

const PER_GROUP = 6;
/** Long lists are found by typing, not listed. */
const ONLY_WHEN_TYPED: ReadonlySet<PaletteGroup> = new Set(['Exercises', 'Settings']);

/**
 * How well `item` matches: 0 the whole label, 1 its start, 2 a word's start, 3 anywhere in it,
 * 4 only through the keywords; null when a word is missing.
 */
export function matchRank(item: PaletteItem, words: readonly string[]): number | null {
  const label = item.label.toLowerCase();
  const all = `${label} ${(item.keywords ?? '').toLowerCase()}`;
  if (!words.every((word) => all.includes(word))) return null;
  const query = words.join(' ');
  if (label === query) return 0;
  if (label.startsWith(query)) return 1;
  if (!words.every((word) => label.includes(word))) return 4;
  return words.every((word) => label.split(/[^\p{L}\p{N}]+/u).some((part) => part.startsWith(word)))
    ? 2
    : 3;
}

/** The sections to show for what is typed: the closest group first, a few items of each. */
export function searchPalette(items: readonly PaletteItem[], text: string): PaletteSection[] {
  const words = text.trim().toLowerCase().split(/\s+/).filter(Boolean);
  const typed = words.length > 0;
  const sections = PALETTE_GROUPS.flatMap((group) => {
    if (!typed && ONLY_WHEN_TYPED.has(group)) return [];
    const ranked = items
      .filter((item) => item.group === group)
      .flatMap((item) => {
        const rank = matchRank(item, words);
        return rank === null ? [] : [{ item, rank }];
      });
    if (typed) {
      ranked.sort(
        (a, b) =>
          a.rank - b.rank ||
          Number(b.item.recent ?? false) - Number(a.item.recent ?? false) ||
          a.item.label.length - b.item.label.length,
      );
    }
    const limit = group === 'Go to' ? ranked.length : PER_GROUP;
    const best = ranked[0]?.rank;
    if (best === undefined) return [];
    return [{ group, best, items: ranked.slice(0, limit).map((r) => r.item) }];
  });
  if (typed) sections.sort((a, b) => a.best - b.best);
  return sections.map(({ group, items: shown }) => ({ group, items: shown }));
}

/** The row after `current` in `count` rows, going round at both ends. */
export function stepRow(current: number, step: 1 | -1, count: number): number {
  return count === 0 ? 0 : (current + step + count) % count;
}
