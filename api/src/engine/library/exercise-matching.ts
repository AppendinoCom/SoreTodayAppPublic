/**
 * Which exercise of the library a name means, as the app compares names
 * (`app/lib/domain/library/exercise_matching.dart`, `domain/text/fold_text.dart`).
 */

/** Lower case without accents and extra spaces: `drep` finds `Drep`, `Zhyby` finds `zhyby`. */
export const foldText = (text: string): string =>
  text
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/ø/g, 'o')
    .replace(/ł/g, 'l')
    .replace(/\s+/g, ' ')
    .trim();

/** Remarks that say how to train it that day, not which exercise it is. */
const REMARK = /\((heavy|back[- ]?off|optional|light weight|v\d+)\)/g;
/** A superset label in front of a name: `A1: Machine Hip Adduction`. */
const SUPERSET_LABEL = /^[a-z]\d\s*:\s*/;

/** Two words that are written as one, apart or with a hyphen. */
const JOINED: Readonly<Record<string, string>> = {
  'pull up': 'pullup',
  'push up': 'pushup',
  'chin up': 'chinup',
  'sit up': 'situp',
  'step up': 'stepup',
  'muscle up': 'muscleup',
  'pull down': 'pulldown',
  'push down': 'pushdown',
  'press down': 'pushdown',
  'pull over': 'pullover',
  'cross over': 'crossover',
  'kick back': 'kickback',
  'skull crusher': 'skullcrusher',
  'ez bar': 'ezbar',
  'ez barbell': 'ezbar',
  'smith machine': 'smith',
  'pec deck': 'pecdeck',
  't bar': 'tbar',
};

/** Other spellings of a word; one word may stand for several. */
const ALIASES: ReadonlyMap<string, readonly string[]> = new Map([
  ['db', ['dumbbell']],
  ['bb', ['barbell']],
  ['kb', ['kettlebell']],
  ['ez', ['ezbar']],
  ['rdl', ['romanian', 'deadlift']],
  ['ohp', ['overhead', 'press']],
  ['flye', ['fly']],
  ['bicep', ['biceps']],
  ['tricep', ['triceps']],
  ['pressdown', ['pushdown']],
  ['calve', ['calf']],
  // Another word for a machine with a fixed path.
  ['lever', ['machine']],
  ['1', ['one']],
  ['single', ['one']],
  ['2', ['two']],
]);

const FILLERS = new Set(['the', 'a', 'an', 'with', 'w', 'and', 'of']);
const NOT_PLURAL = new Set(['biceps', 'triceps', 'abs', 'press', 'cross', 'swiss']);

function singular(word: string): string {
  if (word.length < 3 || !word.endsWith('s') || NOT_PLURAL.has(word) || word.endsWith('ss'))
    return word;
  return /(ches|shes|sses|xes)$/.test(word) ? word.slice(0, -2) : word.slice(0, -1);
}

/** The words that tell an exercise apart, in no order: `Incline DB Curl` and `dumbbell incline curls` give the same words. */
export function nameWords(name: string): Set<string> {
  const text = foldText(name)
    .replace(REMARK, ' ')
    .replace(SUPERSET_LABEL, '')
    .replaceAll('w/', 'with ');
  const words = text
    .split(/[^a-z0-9]+/)
    .filter(Boolean)
    .map(singular);
  const joined: string[] = [];
  for (let i = 0; i < words.length; i++) {
    const pair = JOINED[`${words[i]} ${words[i + 1]}`];
    joined.push(pair ?? words[i] ?? '');
    if (pair !== undefined) i++;
  }
  return new Set(
    joined.filter((word) => !FILLERS.has(word)).flatMap((word) => ALIASES.get(word) ?? [word]),
  );
}

const keyOf = (words: Iterable<string>): string => [...words].sort().join(' ');

/** What two names of the same exercise have in common. */
export const matchKey = (name: string): string => keyOf(nameWords(name));

/**
 * Equipment a name may leave unsaid: `Leg Extension` is the machine, `Hammer Curl` the dumbbell
 * one. Nobody leaves a Smith machine or a band unsaid.
 */
const UNSAID_EQUIPMENT = ['machine', 'sled', 'barbell', 'dumbbell'];

/** Lifts that mean the barbell when a name gives no equipment. */
const BARBELL_BY_DEFAULT = new Set(
  [
    'bench press',
    'incline bench press',
    'decline bench press',
    'close grip bench press',
    'deadlift',
    'romanian deadlift',
    'front squat',
    'bent over row',
    'hip thrust',
    'good morning',
  ].map(matchKey),
);

/** Finds the library's entry for an exercise known by another name. */
export class LibraryMatcher<E extends { name: string }> {
  private readonly byKey = new Map<string, E>();

  constructor(readonly entries: readonly E[]) {
    for (const entry of entries) {
      const key = matchKey(entry.name);
      const known = this.byKey.get(key);
      // Of entries that differ only in a remark, the plainest name wins.
      if (!known || entry.name.length < known.name.length) this.byKey.set(key, entry);
    }
  }

  /**
   * The entry that `name` names: the same words in any order and spelling, or the same words and
   * one piece of equipment the name leaves unsaid, if only one entry fits. Undefined when none or
   * several do; a wrong match would give an exercise the wrong equipment.
   */
  match(name: string): E | undefined {
    const words = nameWords(name);
    if (words.size === 0) return undefined;
    const key = keyOf(words);
    const exact = this.byKey.get(key);
    if (exact) return exact;
    const withEquipment = UNSAID_EQUIPMENT.filter((equipment) => !words.has(equipment)).flatMap(
      (equipment) => {
        const entry = this.byKey.get(keyOf([...words, equipment]));
        return entry ? [{ equipment, entry }] : [];
      },
    );
    if (withEquipment.length === 1) return withEquipment[0]?.entry;
    return BARBELL_BY_DEFAULT.has(key)
      ? withEquipment.find(({ equipment }) => equipment === 'barbell')?.entry
      : undefined;
  }
}
