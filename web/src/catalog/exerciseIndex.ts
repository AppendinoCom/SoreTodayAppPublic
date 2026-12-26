import type { CatalogExercise } from '../api/types';
import { byBody, canonicalMuscle, muscleMatches } from './muscles';
import { foldText, nameWords } from './nameWords';
import { englishName } from './shownExercises';
import { muscleWord } from './shownWords';

/**
 * Finding and filing exercises as the app does (`exercise_list_logic.dart`,
 * `browsableExercises`); `fixtures/exercise-search.json` holds the two together.
 */

/** Which exercises are shown, by where they come from. */
export type ExerciseScope = 'all' | 'used' | 'mine' | 'library';
export type ExerciseGrouping = 'alphabet' | 'muscle';

/** What the gym trained at lacks, by the exercises that cannot be done there. */
export type Lacks = ReadonlyMap<string, readonly string[]>;

export interface ExerciseFilter {
  query: string;
  /** Any of them; a whole region (`Back`) takes every muscle of it. Empty for all. */
  muscles: readonly string[];
  equipment: readonly string[];
  scope: ExerciseScope;
  /** Leaves out what the gym has no equipment for. */
  lacks: Lacks | null;
}

export const ANY_EXERCISE: ExerciseFilter = {
  query: '',
  muscles: [],
  equipment: [],
  scope: 'all',
  lacks: null,
};

/** What the lists read of an exercise. */
export type Listed = Pick<
  CatalogExercise,
  'id' | 'name' | 'primary_muscles' | 'equipment' | 'source' | 'library_id' | 'is_archived'
>;

interface Entry<T> {
  exercise: T;
  name: string;
  /** The name and its words as they are matched: `DB Curls` is found as `dumbbell curl` too. */
  text: string;
  words: readonly string[];
}

export interface ExerciseIndex<T extends Listed> {
  entries: readonly Entry<T>[];
  used: ReadonlySet<string>;
}

const UNPAIRED = '-';
const isPaired = ({ library_id: id }: Listed): boolean => id !== null && id !== UNPAIRED;

/**
 * None the lifter archived, and no library exercise that one of a program's or their own already
 * is, unless they trained it under that name.
 */
function browsable<T extends Listed>(exercises: readonly T[], used: ReadonlySet<string>): T[] {
  const taken = new Set(
    exercises
      .filter((each) => each.source !== 'library' && !each.is_archived)
      .flatMap(({ library_id: id }) => id ?? []),
  );
  return exercises.filter(
    (each) =>
      !each.is_archived &&
      (each.source !== 'library' || !taken.has(each.library_id ?? '') || used.has(each.id)),
  );
}

function entryOf<T extends Listed>(exercise: T): Entry<T> {
  const name = foldText(exercise.name);
  const english = englishName(exercise.id);
  const original = english === undefined ? '' : ` ${foldText(english)}`;
  // By the name in the data and by the one that is shown, in the language of the page.
  const muscles = exercise.primary_muscles
    .flatMap((muscle) => [foldText(muscle), foldText(muscleWord(muscle))])
    .join(' ');
  return {
    exercise,
    name,
    text: `${name}${original} ${[...nameWords(english ?? exercise.name)].join(' ')} ${muscles}`,
    words: name.split(/[^\p{L}\p{N}]+/u),
  };
}

/** The exercises made ready for searching once, so that a key pressed only compares strings. */
export const exerciseIndex = <T extends Listed>(
  exercises: readonly T[],
  used: ReadonlySet<string> = new Set(),
): ExerciseIndex<T> => ({
  entries: browsable(exercises, used)
    .map(entryOf)
    .sort((a, b) => a.exercise.name.localeCompare(b.exercise.name)),
  used,
});

/** Each typed word with its other spelling: `db` finds `dumbbell`, `rdl` both its words. */
function wordsOf(query: string) {
  return foldText(query)
    .split(' ')
    .filter(Boolean)
    .map((word) => ({ word, others: [...nameWords(word)].filter((other) => other !== word) }));
}

function matcherOf(query: string): (entry: Entry<Listed>) => boolean {
  const words = wordsOf(query);
  const id = query.trim().toLowerCase();
  return ({ text, exercise }) =>
    (id !== '' && exercise.id.toLowerCase() === id) ||
    words.every(
      ({ word, others }) =>
        text.includes(word) || (others.length > 0 && others.every((each) => text.includes(each))),
    );
}

/** Whether a name is what was typed, for lists of exercises that are not the catalogue. */
export function nameMatcher(query: string): (name: string) => boolean {
  const matches = matcherOf(query);
  const nothing = { primary_muscles: [], equipment: [], library_id: null, is_archived: false };
  return (name) => matches(entryOf({ ...nothing, id: '', name, source: 'program' }));
}

/** The name itself, then a name that begins so, then one with a word that does. */
function rankOf(query: string): (entry: Entry<Listed>) => number {
  const text = foldText(query);
  const [first = ''] = text.split(' ');
  return ({ name, words }) => {
    if (name === text) return 0;
    if (name.startsWith(text)) return 1;
    return words.some((word) => word.startsWith(first)) ? 2 : 3;
  };
}

function isInScope({ used }: ExerciseIndex<Listed>, exercise: Listed, scope: ExerciseScope) {
  if (scope === 'used') return used.has(exercise.id);
  if (scope === 'mine') return exercise.source === 'own';
  return scope === 'all' || exercise.source === 'library' || isPaired(exercise);
}

const foundBy = (exercise: Listed, muscles: readonly string[]): string | undefined =>
  [...muscles]
    .sort(byBody)
    .find((wanted) => exercise.primary_muscles.some((muscle) => muscleMatches(wanted, muscle)));

const passes = (index: ExerciseIndex<Listed>, exercise: Listed, filter: ExerciseFilter): boolean =>
  !filter.lacks?.has(exercise.id) &&
  isInScope(index, exercise, filter.scope) &&
  (filter.muscles.length === 0 || foundBy(exercise, filter.muscles) !== undefined) &&
  (filter.equipment.length === 0 ||
    exercise.equipment.some((item) => filter.equipment.includes(item)));

/** The exercises that pass, by name; with a query the closest names first, the shorter before. */
export function findExercises<T extends Listed>(
  index: ExerciseIndex<T>,
  filter: ExerciseFilter,
): T[] {
  const matches = matcherOf(filter.query);
  const found = index.entries.filter(
    (entry) => passes(index, entry.exercise, filter) && matches(entry),
  );
  if (filter.query.trim() !== '') {
    const rank = rankOf(filter.query);
    const ranks = new Map(found.map((entry) => [entry, rank(entry)]));
    found.sort((a, b) => ranks.get(a)! - ranks.get(b)! || a.name.length - b.name.length);
  }
  return found.map(({ exercise }) => exercise);
}

/** A run of exercises under a letter or a muscle; the title is empty for those with no muscle. */
export interface ExerciseGroup<T> {
  title: string;
  exercises: T[];
}

const CONSONANTS = 'ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';

/**
 * The first letter, for Korean the first consonant; `#` for a digit or a Chinese character, of
 * which there are too many to be headings.
 */
function initialOf({ name }: Listed): string {
  // Folding takes a Korean syllable apart; put together it has its place in the alphabet.
  const [first = ''] = foldText(name).normalize('NFC').toUpperCase();
  const syllable = first.charCodeAt(0) - 0xac00;
  if (syllable >= 0 && syllable < 11172) return CONSONANTS.charAt(Math.floor(syllable / 588));
  return /\p{L}/u.test(first) && !/\p{Script=Han}/u.test(first) ? first : '#';
}

const byLetter = (a: string, b: string): number =>
  (a === '#') === (b === '#') ? a.localeCompare(b) : a === '#' ? 1 : -1;

/** What was found by its first letter or its muscle; the muscle it was looked for by, if any. */
export function groupExercises<T extends Listed>(
  found: readonly T[],
  grouping: ExerciseGrouping,
  muscles: readonly string[] = [],
): ExerciseGroup<T>[] {
  const groups = new Map<string, T[]>();
  for (const exercise of found) {
    const title =
      grouping === 'alphabet'
        ? initialOf(exercise)
        : (foundBy(exercise, muscles) ?? canonicalMuscle(exercise.primary_muscles[0] ?? ''));
    groups.set(title, [...(groups.get(title) ?? []), exercise]);
  }
  return [...groups]
    .map(([title, exercises]) => ({ title, exercises }))
    .sort((a, b) => (grouping === 'alphabet' ? byLetter : byBody)(a.title, b.title));
}

/** Those trained last, the latest first; with `lacks` only what the gym has equipment for. */
export function recentExercises<T extends Listed>(
  { entries }: ExerciseIndex<T>,
  lastTrained: ReadonlyMap<string, string>,
  lacks: Lacks | null = null,
  limit = 8,
): T[] {
  const at = ({ id }: Listed): number => Date.parse(lastTrained.get(id) ?? '');
  return entries
    .map(({ exercise }) => exercise)
    .filter(({ id }) => lastTrained.has(id) && !lacks?.has(id))
    .sort((a, b) => at(b) - at(a))
    .slice(0, limit);
}
