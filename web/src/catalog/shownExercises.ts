import { hasPlanTexts, planText } from '../text/planTexts';
import { language } from '../text/text';
import { sayPlan, sayPlanNames } from './shownPlans';

/**
 * The library's exercises in the language of the page. The API answers in English, for every
 * client alike; the names and steps in the other languages are the app's files, by library id.
 * What a program brought is known by its texts (planTexts.ts); what the lifter named keeps its name.
 */

type Names = Readonly<Record<string, string>>;
type Steps = Readonly<Record<string, readonly string[]>>;

const NAMES = import.meta.glob<Names>('../../../app/assets/library/names/*.json', {
  import: 'default',
});
const STEPS = import.meta.glob<Steps>('../../../app/assets/library/steps/*.json', {
  import: 'default',
});

const LIBRARY = 'lib.';
/** The lifter's own exercises have a random id, those of the programs a readable one. */
const OWN = /^(own\.|[\da-f]{8}-)/i;
/** What is saved goes back to the lifter or into a file, so it stays as the server wrote it. */
const AS_WRITTEN = /^\/v1\/plan-file/;

let names: Names = {};
/** The English names met so far, by exercise: a search finds an exercise by both. */
const english = new Map<string, string>();

const fileOf = <T>(files: Record<string, () => Promise<T>>) =>
  Object.entries(files).find(([path]) => path.endsWith(`/${language()}.json`))?.[1];

/** Puts the names of a language in place. */
export function setExerciseNames(next: Names): void {
  names = next;
  english.clear();
}

/** Loads the names in the language of the page; without them they are in English. */
export async function loadExerciseNames(): Promise<void> {
  try {
    setExerciseNames((await fileOf(NAMES)?.()) ?? {});
  } catch {
    setExerciseNames({});
  }
}

/** The steps of every library exercise in the language of the page; `null` for English. */
export const loadExerciseSteps = async (): Promise<Steps | null> =>
  (await fileOf(STEPS)?.()) ?? null;

/** The library's number of an exercise, by its id or what it is paired with. */
export const libraryNumber = (id: string, pairedWith: string | null = null): string | null =>
  id.startsWith(LIBRARY) ? id.slice(LIBRARY.length) : pairedWith;

/** The steps to show: the translated ones, unless the exercise has other steps of its own. */
export const shownSteps = (
  steps: readonly string[],
  translated: readonly string[] | undefined,
): readonly string[] => (translated?.length === steps.length ? translated : steps);

export function shownExerciseName(id: string, name: string): string {
  const shown = id.startsWith(LIBRARY)
    ? names[id.slice(LIBRARY.length)]
    : OWN.test(id)
      ? undefined
      : planText(name);
  if (shown === undefined || shown === name) return name;
  english.set(id, name);
  return shown;
}

/** The English name of an exercise shown under another one. */
export const englishName = (id: string): string | undefined => english.get(id);

type Fields = Record<string, unknown>;

function rename(fields: Fields, idField: string, nameField: string): void {
  const id = fields[idField];
  const name = fields[nameField];
  if (typeof id !== 'string' || typeof name !== 'string') return;
  fields[nameField] = shownExerciseName(id, name);
}

/** Names the exercises inside an answer, however deep, in place. */
function renameIn(value: unknown): void {
  if (Array.isArray(value)) return value.forEach(renameIn);
  if (typeof value !== 'object' || value === null) return;
  const fields = value as Fields;
  // A routine and a program have an id and a name too.
  if (String(fields['id']).startsWith(LIBRARY) || fields['source'] === 'program')
    rename(fields, 'id', 'name');
  rename(fields, 'exercise_id', 'name');
  rename(fields, 'exercise_id', 'exercise_name');
  const byId = fields['exercise_names'];
  if (typeof byId === 'object' && byId !== null) {
    for (const [id, name] of Object.entries(byId))
      if (typeof name === 'string') (byId as Fields)[id] = shownExerciseName(id, name);
  }
  sayPlanNames(fields);
  Object.values(fields).forEach(renameIn);
}

/** An answer of the API with exercises and ready-made plans in the language of the page. */
export function withShownNames<T>(path: string, answer: T): T {
  const isEnglish = Object.keys(names).length === 0 && !hasPlanTexts();
  if (isEnglish || AS_WRITTEN.test(path)) return answer;
  renameIn(answer);
  sayPlan(path, answer);
  return answer;
}
