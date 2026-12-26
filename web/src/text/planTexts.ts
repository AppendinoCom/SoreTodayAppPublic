import { language } from './text';

/**
 * The texts of the ready-made plans in the language of the page: names of days and weeks, notes,
 * descriptions. Plans are stored in English, a lifter's copy too, so a text is known again by its
 * English words (`app/assets/plan_texts/`, the app's files) and only ever shown.
 */

type Texts = Readonly<Record<string, string>>;

const FILES = import.meta.glob<Texts>('../../../app/assets/plan_texts/*.json', {
  import: 'default',
});

/** Names many lifters give a routine of their own, which stays as they wrote it. */
const EVERYDAY = /^(push|pull|legs|(upper|lower|full) ?(body)?)( [a-f\d])?$/i;

let texts: Texts = {};

/** Puts the texts of a language in place. */
export function setPlanTexts(next: Texts): void {
  texts = next;
}

/** Whether plans are shown in another language than they are stored in. */
export const hasPlanTexts = (): boolean => Object.keys(texts).length > 0;

/** Loads the texts in the language of the page; without them plans are in English. */
export async function loadPlanTexts(): Promise<void> {
  const file = Object.entries(FILES).find(([path]) => path.endsWith(`/${language()}.json`));
  try {
    setPlanTexts((await file?.[1]()) ?? {});
  } catch {
    setPlanTexts({});
  }
}

const known = (text: string): string => (Object.hasOwn(texts, text) ? (texts[text] ?? text) : text);

/** A text of a program, paragraph by paragraph: a lifter may have added one of their own. */
export const planText = (text: string): string =>
  text.includes('\n\n') ? text.split('\n\n').map(known).join('\n\n') : known(text);

/** The name of a routine or a workout, which may be the lifter's own word for it. */
export const routineText = (name: string): string =>
  EVERYDAY.test(name.trim()) ? name : planText(name);
