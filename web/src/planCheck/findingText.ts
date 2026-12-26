import type { PlanCheck, PlanFinding } from '../api/types';
import { englishName } from '../catalog/shownExercises';
import { muscleWord } from '../catalog/shownWords';
import { countOfDays } from '../text/counts';
import { planText } from '../text/planTexts';
import { oneOf, sentenceReader, type PlaceReaders } from '../text/sentences';
import { inSentence, language, tc } from '../text/text';
import { minutesText, setsText } from './checkText';
import { CHECK_NAMES, FIXES, REASONS, TITLES, WEEKS } from './findingPhrases';

/**
 * What the plan check found, in the language of the page. The server writes finished English
 * sentences, for the app's assistant and other clients too; they are read back by their pattern.
 */

/** The lifts and movements by the server's words, which are lower case inside a sentence. */
const MOVEMENTS: Readonly<Record<string, string>> = {
  squat: tc('movement', 'Squat'),
  'hip hinge': tc('movement', 'Hip hinge'),
  'horizontal push': tc('movement', 'Horizontal push'),
  'overhead push': tc('movement', 'Overhead push'),
  row: tc('movement', 'Row'),
  'vertical pull': tc('movement', 'Vertical pull'),
  'bench press': tc('movement', 'Bench press'),
  deadlift: tc('movement', 'Deadlift'),
  'overhead press': tc('movement', 'Overhead press'),
};

const movement = (found: string): string => MOVEMENTS[found.toLowerCase()] ?? found;

const NUMBER = '\\d+(?:\\.\\d+)?';
const SETS = { pattern: `${NUMBER} sets?`, say: (found: string) => setsText(parseFloat(found)) };
const COUNT = { pattern: NUMBER };

/** Places that read the same in every plan. */
const COUNTED: PlaceReaders = {
  ...{ sets: SETS, nextSets: SETS, push: SETS, pull: SETS, quad: SETS, hinge: SETS },
  days: { pattern: `${NUMBER} days?`, say: (found) => countOfDays(parseFloat(found)) },
  minutes: { pattern: `${NUMBER} min`, say: (found) => minutesText(parseFloat(found)) },
  ...{ share: COUNT, min: COUNT, max: COUNT, week: COUNT },
  weeks: { pattern: '[\\d–, .]+' },
  muscle: { pattern: "[A-Za-z][A-Za-z /'-]*", say: muscleWord },
  lift: { pattern: 'Squat|Bench press|Deadlift|Overhead press', say: movement },
  movement: {
    pattern: oneOf(Object.keys(MOVEMENTS)),
    say: (found) => inSentence(movement(found)),
  },
};

/** The days and exercises are known by the names they have in this plan. */
function placesOf(check: PlanCheck): PlaceReaders {
  const days = new Set(check.weeks.flatMap((week) => week.days.map((day) => day.name)));
  const day = { pattern: oneOf([...days]), say: planText };
  const shown = new Map(
    Object.entries(check.exercise_names).map(([id, name]) => [englishName(id) ?? name, name]),
  );
  const exercise = {
    pattern: oneOf([...shown.keys()]),
    say: (found: string) => shown.get(found) ?? found,
  };
  return { ...COUNTED, day, nextDay: day, exercise };
}

export type FindingWords = Pick<PlanFinding, 'title' | 'text' | 'fix' | 'weeks'>;

/** Says the findings of a check. English stays as the server wrote it. */
export function findingReader(check: PlanCheck): (finding: PlanFinding) => FindingWords {
  if (language() === 'en') return (finding) => finding;
  const places = placesOf(check);
  const title = sentenceReader([...TITLES, ...CHECK_NAMES], places);
  const reason = sentenceReader(REASONS, places);
  const fix = sentenceReader(FIXES, places);
  const weeks = sentenceReader(WEEKS, places);
  return (finding) => ({
    title: title(finding.title),
    text: reason(finding.text),
    fix: finding.fix === null ? null : fix(finding.fix),
    weeks: finding.weeks === null ? null : weeks(finding.weeks),
  });
}

/** The name of a check. */
export const checkName = sentenceReader(CHECK_NAMES);
