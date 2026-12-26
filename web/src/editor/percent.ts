import type { PlanLoad } from '../api/types';
import { formatWeightOf, type WeightUnit } from '../prefs/appPrefs';
import type { PlannedSet, SlotDocument } from './model';
import { t } from '../text/text';

/** How heavy a planned set is as a share of a one-rep max: `75`, or `75-80` as its two ends. */
export interface PercentTarget {
  min: number;
  max: number;
}

const FORM = /^(\d{1,3}(?:[.,]\d+)?)(?:[-–](\d{1,3}(?:[.,]\d+)?))?$/;

/**
 * A percentage as the lifter or a plan writes it: `75`, `72,5`, `75 %`, `75–80%`. Null when it is
 * anything but one or two numbers over zero; a range written the wrong way round is turned. The
 * app's `PercentTarget.tryParse` and the server read the same.
 */
export function readPercent(raw: unknown): PercentTarget | null {
  const match = FORM.exec(String(raw ?? '').replace(/[\s%]/g, ''));
  if (!match) return null;
  const [from, to] = [match[1], match[2] ?? match[1]].map((text) =>
    Number(text!.replace(',', '.')),
  ) as [number, number];
  return from <= 0 || to <= 0 ? null : { min: Math.min(from, to), max: Math.max(from, to) };
}

/** As a planned set keeps it: `75`, `72.5`, `75-80`. */
export const percentLabel = ({ min, max }: PercentTarget): string =>
  min === max ? `${min}` : `${min}-${max}`;

/** As a page writes it, with an en dash: `75–80`. */
export const shareText = ({ min, max }: PercentTarget): string =>
  min === max ? `${min}` : `${min}–${max}`;

const targetsOf = (sets: readonly PlannedSet[]): PercentTarget[] =>
  sets.flatMap((set) => readPercent(set.percent) ?? []);

/** Only a weight can be a percentage, so a slot logged by time or in words has none. */
export const takesPercent = (slot: SlotDocument): boolean =>
  (slot.input ?? 'numeric') === 'numeric';

/** The percentages of the working sets, one for each entry that has any. */
export const workingPercents = (slot: SlotDocument): PercentTarget[] =>
  takesPercent(slot)
    ? targetsOf((slot.sets ?? []).filter((set) => (set.type ?? 'working') === 'working'))
    : [];

/** Whether any set of the slot, a warm-up included, is planned as a percentage. */
export const usesPercent = (slot: SlotDocument): boolean =>
  takesPercent(slot) &&
  [slot.warmups, slot.sets, slot.extensions].some((sets) => targetsOf(sets ?? []).length > 0);

/** The exercise whose maximum the slot's percentages count from. */
export const maxExerciseOf = (slot: SlotDocument): string => slot.percentOf ?? slot.exercise ?? '';

/** Counts the percentages from another exercise's maximum; from its own when that is picked. */
export const withMaxOf =
  (exerciseId: string) =>
  (slot: SlotDocument): SlotDocument => {
    const next: SlotDocument = { ...slot };
    if (exerciseId === slot.exercise) delete next.percentOf;
    else next.percentOf = exerciseId;
    return next;
  };

/** What is said of the maximum itself, under the exercise it is of; null while there is nothing. */
export function maxText(
  load: PlanLoad | undefined,
  slot: SlotDocument,
  unit: WeightUnit,
): string | null {
  if (!usesPercent(slot)) return null;
  const onSave = t('New percentages get a weight when you save');
  if (load === undefined) return onSave;
  if (load.one_rep_max_kg === null) return t('Not known yet: no recent sets of 12 reps or fewer');
  if (load.loads.length === 0) return t('Bodyweight exercise: no weight is worked out');
  const max = t('≈ {weight} from the last 4 months', {
    weight: formatWeightOf(load.one_rep_max_kg, unit),
  });
  const all = targetsOf([...(slot.warmups ?? []), ...(slot.sets ?? [])]);
  return all.every((percent) => weightText(load, [percent], unit)) ? max : `${max}. ${onSave}`;
}

/** What the server worked out for the slot (`percent_loads`); undefined when it has not. */
export const loadOf = (loads: readonly PlanLoad[], slot: SlotDocument): PlanLoad | undefined =>
  loads.find((load) => load.exercise_id === slot.exercise && load.max_of === maxExerciseOf(slot));

/**
 * The weights the server gives for percentages, from the lightest to the heaviest: `90 kg`,
 * `90–95 kg`. Null when it gives none for one of them, such as one typed since the plan was saved.
 */
export function weightText(
  load: PlanLoad | undefined,
  percents: readonly PercentTarget[],
  unit: WeightUnit,
): string | null {
  const known = percents.map((percent) =>
    load?.loads.find((each) => each.percent === percentLabel(percent)),
  );
  if (known.length === 0 || known.includes(undefined)) return null;
  const inUnit = (kilograms: number) => formatWeightOf(kilograms, unit, 2);
  const from = inUnit(Math.min(...known.map((each) => each!.from_kg)));
  const to = inUnit(Math.max(...known.map((each) => each!.to_kg)));
  return from === to ? from : `${from.replace(` ${unit}`, '')}–${to}`;
}

/**
 * Percentages with what they come to, as the app words them: `75% · 90 kg`, a range over all of
 * them where they differ, `75% 1RM` while the maximum is not known, and
 * `75% of Back Squat · 90 kg` where it is another exercise's.
 */
export function percentText(
  percents: readonly PercentTarget[],
  weight: string | null,
  maxOf: string | null,
): string {
  const share = `${shareText({
    min: Math.min(...percents.map(({ min }) => min)),
    max: Math.max(...percents.map(({ max }) => max)),
  })}%`;
  const of = maxOf === null ? null : t('{share} of {exercise}', { share, exercise: maxOf });
  return weight ? `${of ?? share} · ${weight}` : (of ?? t('{share} 1RM', { share }));
}

/** Says the percentage a slot's working sets are planned at; null when they have none. */
export type PercentWords = (slot: SlotDocument) => string | null;

/** {@link percentText} of the working sets of a slot, by what the server says of the plan. */
export const percentWords =
  ({
    loads = [],
    unit = 'kg',
    nameOf,
  }: {
    loads?: readonly PlanLoad[] | undefined;
    unit?: WeightUnit | undefined;
    nameOf?: ((id: string) => string | undefined) | undefined;
  } = {}): PercentWords =>
  (slot) => {
    const percents = workingPercents(slot);
    if (percents.length === 0) return null;
    const other = slot.percentOf && slot.percentOf !== slot.exercise ? slot.percentOf : null;
    return percentText(
      percents,
      weightText(loadOf(loads, slot), percents, unit),
      other && (nameOf?.(other) ?? t('another exercise')),
    );
  };
