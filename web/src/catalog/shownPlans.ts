import { planText, routineText } from '../text/planTexts';

/**
 * The ready-made plans inside the answers of the API, in the language of the page. Only what is
 * read and never sent back is put into words here; the documents of the editors stay as stored.
 */

type Fields = Record<string, unknown>;
type Say = (text: string) => string;

/** Names of a plan beside something else: a run, a workout, a day of the week. */
const BESIDE: Readonly<Record<string, Say>> = {
  program_name: planText,
  day_name: planText,
  routine_name: routineText,
  plan_note: planText,
};

/** The fields of a plan that is only looked at. */
const PLAN_FIELDS = ['name', 'summary', 'description', 'label', 'note', 'restNote'];

/** The catalogue of ready-made plans, and plans shared by a link. */
const CATALOG = /^\/v1\/catalog\/plans/;
const SHARED = /^\/v1\/public\/shares/;

const sayAt = (fields: Fields, field: string, say: Say): void => {
  const text = fields[field];
  if (typeof text === 'string') fields[field] = say(text);
};

/** Says what stands beside other things, in place. */
export function sayPlanNames(fields: Fields): void {
  for (const [field, say] of Object.entries(BESIDE)) sayAt(fields, field, say);
}

/** Says every text of a plan, however deep, in place. */
function sayAll(value: unknown, say: Say): void {
  if (Array.isArray(value)) return value.forEach((each) => sayAll(each, say));
  if (typeof value !== 'object' || value === null) return;
  const fields = value as Fields;
  for (const field of PLAN_FIELDS) sayAt(fields, field, field === 'name' ? say : planText);
  Object.values(fields).forEach((each) => sayAll(each, say));
}

/** Says the plan an answer is, where it is one of ours or one shared. */
export function sayPlan(path: string, answer: unknown): void {
  if (CATALOG.test(path)) sayAll(answer, planText);
  if (SHARED.test(path)) sayAll(answer, routineText);
}
