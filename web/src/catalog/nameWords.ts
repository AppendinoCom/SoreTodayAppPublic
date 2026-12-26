/**
 * The words that tell an exercise apart, as the app compares names
 * (`app/lib/domain/library/exercise_matching.dart`, `domain/text/fold_text.dart`); the shared cases
 * of `fixtures/exercise-search.json` hold the two together.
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
const ALIASES: Readonly<Record<string, readonly string[]>> = {
  db: ['dumbbell'],
  bb: ['barbell'],
  kb: ['kettlebell'],
  ez: ['ezbar'],
  rdl: ['romanian', 'deadlift'],
  ohp: ['overhead', 'press'],
  flye: ['fly'],
  bicep: ['biceps'],
  tricep: ['triceps'],
  pressdown: ['pushdown'],
  calve: ['calf'],
  // Another word for a machine with a fixed path.
  lever: ['machine'],
  1: ['one'],
  single: ['one'],
  2: ['two'],
};

const FILLERS = new Set(['the', 'a', 'an', 'with', 'w', 'and', 'of']);
const NOT_PLURAL = new Set(['biceps', 'triceps', 'abs', 'press', 'cross', 'swiss']);

function singular(word: string): string {
  if (word.length < 3 || !word.endsWith('s') || NOT_PLURAL.has(word) || word.endsWith('ss'))
    return word;
  return /(ches|shes|sses|xes)$/.test(word) ? word.slice(0, -2) : word.slice(0, -1);
}

/** `Incline DB Curl` and `dumbbell incline curls` give the same words. */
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
    joined.push(pair ?? words[i]!);
    if (pair !== undefined) i++;
  }
  return new Set(
    joined.filter((word) => !FILLERS.has(word)).flatMap((word) => ALIASES[word] ?? [word]),
  );
}
