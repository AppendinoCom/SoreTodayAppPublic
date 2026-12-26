import type { CatalogPlanDay, CatalogPlanDetail, PlanLoad } from '../api/types';
import { exerciseNameIn } from '../catalog/exerciseName';
import { intensityText, restsText, rirText, workingText } from '../editor/cells';
import type { SlotDocument } from '../editor/model';
import { percentWords } from '../editor/percent';
import { slotSets } from '../editor/sets';
import type { EffortShown } from '../prefs/effort';
import type { WeightUnit } from '../prefs/appPrefs';
import { planText } from '../text/planTexts';

/** An exercise by its name, with its video where the plan has one. */
export interface Named {
  id: string;
  name: string;
  videoUrl: string | null;
}

/** One exercise of a day as the page says it; an empty text where the plan says nothing. */
export interface PlanRow {
  id: string;
  exercise: Named;
  /** `A1`, `A2`: which superset it belongs to and its place there. */
  superset: string;
  warmups: number;
  /** How many sets it asks for after them. */
  asked: number;
  working: string;
  /** What the last sets are: the technique by its name, else the kinds of sets. */
  intensity: string;
  effort: string;
  load: string;
  rest: string;
  note: string;
  instead: Named[];
}

export interface PlanDayView {
  id: string;
  name: string;
  note: string;
  rows: PlanRow[];
  sets: number;
}

/** What a plan is read from: a ready-made one, or the lifter's own with the weights it comes to. */
export interface ReadPlan {
  week: Pick<CatalogPlanDetail['week'], 'days'>;
  exercises: readonly Pick<
    CatalogPlanDetail['exercises'][number],
    'id' | 'name' | 'note' | 'video_url' | 'substitution_ids'
  >[];
  techniques: readonly Pick<CatalogPlanDetail['techniques'][number], 'id' | 'name'>[];
  loads?: readonly PlanLoad[] | undefined;
  unit?: WeightUnit | undefined;
}

/** `2-3 min` with the en dash of the page. */
const ranged = (text: string): string => text.replace(/(\d)-(\d)/g, '$1–$2');

/** The place of each slot in its superset, the supersets lettered as they come: `A1`, `A2`, `B1`. */
function supersetPlaces(slots: readonly SlotDocument[]): Map<string, string> {
  const groups = [...new Set(slots.flatMap((slot) => slot.superset ?? []))]
    .map((group) => slots.filter((slot) => slot.superset === group))
    // A week may leave out all but one of them.
    .filter((members) => members.length > 1);
  return new Map(
    groups.flatMap((members, at) =>
      members.map(({ id }, place) => [id, `${String.fromCharCode(65 + at)}${place + 1}`] as const),
    ),
  );
}

const restOf = (slot: SlotDocument) =>
  ranged(planText(slot.restNote?.trim() ?? '') || restsText(slot));

function rowsOf(day: CatalogPlanDay, plan: ReadPlan, effort: EffortShown): PlanRow[] {
  const slots = day.slots as SlotDocument[];
  const known = new Map(plan.exercises.map((exercise) => [exercise.id, exercise]));
  const named = (id: string): Named => ({
    id,
    name: exerciseNameIn(known, id, false),
    videoUrl: known.get(id)?.video_url ?? null,
  });
  const percent = percentWords({
    ...{ loads: plan.loads, unit: plan.unit },
    nameOf: (id) => known.get(id)?.name,
  });
  const places = supersetPlaces(slots);
  return slots.map((slot) => {
    const id = slot.exercise ?? '';
    const { warmups, working, intensity } = slotSets(slot);
    const technique = plan.techniques.find((each) => each.id === slot.technique)?.name;
    return {
      id: slot.id,
      exercise: named(id),
      superset: places.get(slot.id) ?? '',
      warmups: warmups.length,
      asked: working.length + intensity.length,
      working: workingText(slot),
      intensity: technique === undefined ? intensityText(slot) : planText(technique),
      effort: effort === null ? '' : rirText(slot, effort),
      load: percent(slot) ?? '',
      rest: restOf(slot),
      note: planText((slot.note ?? known.get(id)?.note ?? '').trim()),
      instead: (slot.subs ?? known.get(id)?.substitution_ids ?? []).map(named),
    };
  });
}

/** The days the week trains, as the page shows them; a day of rest has nothing to show. */
export const daysOf = (plan: ReadPlan, effort: EffortShown): PlanDayView[] =>
  plan.week.days
    .filter((day) => day.slots.length > 0)
    .map((day) => {
      const rows = rowsOf(day, plan, effort);
      return {
        ...{ id: day.id, name: planText(day.name), note: planText(day.note?.trim() ?? ''), rows },
        sets: rows.reduce((sum, row) => sum + row.asked, 0),
      };
    });

/** A piece of a program's text, and whether its author marked it `**strong**`. */
export interface TextPiece {
  text: string;
  isStrong: boolean;
}

/** The only markup the program files use; a mark without its pair stays as it is written. */
export function emphasised(text: string): TextPiece[] {
  const parts = text.split('**');
  // An even count of parts means the last mark has no pair.
  if (parts.length % 2 === 0) {
    const tail = parts.pop();
    parts.push(`${parts.pop()}**${tail}`);
  }
  return parts
    .map((part, index) => ({ text: part, isStrong: index % 2 === 1 }))
    .filter((piece) => piece.text !== '');
}
