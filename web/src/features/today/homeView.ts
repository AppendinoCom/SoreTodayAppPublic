import { weekName, type PlanUnit } from '../../editor/planUnit';
import type {
  ExerciseHistory,
  RecentTraining,
  Routine,
  SlotDocument,
  TodayPlan,
  WeekPlan,
} from '../../api/types';
import type { CardioCatalogue } from '../../cardio/types';
import { percentWords, type PercentWords } from '../../editor/percent';
import { describeTargets } from '../../editor/sets';
import { formatClock, formatMeters } from '../../lib/format';
import { plannedStart } from '../../live/start/plannedStart';
import type { StartRequest } from '../../live/start/startRequest';
import type { ProgramDayAt } from '../../smart/adaptedDay';
import { CARDIO_PATH, SMART_PATH, smartPath } from '../../smart/smartPath';
import { formatWeightOf, type WeightUnit } from '../../prefs/appPrefs';
import type { EffortShown } from '../../prefs/effort';
import type { PlanNames } from '../../programs/plannedName';
import { itemLength, itemTitle, keptItems, type HomeItem } from './homeWeek';
import { programPlanPath, routinePlanPath } from '../../programs/paths';
import { isWaiting, waitingOf, waitingText, type Waiting } from '../../programs/runWaits';
import { isRestDay, nextTraining, type NextTraining } from './restView';
import { countOfExercises } from '../../text/counts';
import { routineText } from '../../text/planTexts';
import { t } from '../../text/text';

export type ProgramToday = NonNullable<TodayPlan['program']>;

export interface PreviewSlot {
  id: string;
  exerciseId: string | null;
  name: string;
  /** "3 × 8-10 · RIR 1", as it is trained if it starts now. */
  plan: string;
  /** The same as the program or the routine has it, when today's Readiness made it easier. */
  asPlanned: string | null;
  /** As it is planned. */
  document: SlotDocument;
}

/** What Home's first panel says: the training up next, or that nothing is planned. */
export interface UpNext {
  eyebrow: string;
  title: string;
  meta: string[];
  /** The kind of an easy week: "Deload week". */
  weekNote: string | null;
  slots: PreviewSlot[];
  /** What Start begins; null where there is nothing to train. */
  start: StartRequest | null;
  /** Where it opens; with nothing planned, what to do instead. */
  links: HomeLink[];
  /** The program done, and the cycle it was in: what is offered is the next one. */
  done: { programId: string; cycle: number } | null;
  /** The program is paused or has not begun: it is set going again before anything is trained. */
  waiting: Waiting | null;
  /** The program day can be skipped. */
  skippable: boolean;
  /** The day of the program it is, where the lifter can train it. */
  programDay: ProgramDayAt | null;
  /** What else today has to train. */
  also: AlsoToday[];
  /** Today is a rest day, and what is trained after it. */
  rest: { today: string; next: NextTraining | null } | null;
}

export interface HomeLink {
  label: string;
  to: string;
  /** The way on where there is nothing to start. */
  isMain?: boolean;
}

/** One more thing planned for today. */
export interface AlsoToday {
  id: string;
  title: string;
  length: string | null;
  start: StartRequest | null;
}

export interface UpNextContext {
  /** The week as the weekly plan has it; undefined when it could not be read. */
  week: WeekPlan | undefined;
  routines: readonly Routine[];
  exerciseName: (id: string) => string;
  catalogue: CardioCatalogue | undefined;
  /** How many weeks the running program has; null while unknown. */
  weekCount: number | null;
  /** What its weeks are called. */
  planUnit: PlanUnit;
  /** A coach plans for this lifter, who cannot open the editors. */
  managed: boolean;
  /** The lifter's own Home, not the one a coach sees of a client: a Smart workout is on offer. */
  trains: boolean;
  /** How effort shows for a program or routine that chose `own`. */
  effort: (own: unknown) => EffortShown;
  unit: WeightUnit;
  /** The exercises Readiness makes easier today, by slot id. */
  eased?: ReadonlyMap<string, SlotDocument> | undefined;
}

/** Planned percentages with the weight they come to for the lifter now. */
const percentsBy = (
  { percent_loads: loads }: Pick<Routine, 'percent_loads'>,
  { unit, exerciseName: nameOf }: UpNextContext,
): PercentWords => percentWords({ loads, unit, nameOf });

type SlotNamed = Pick<PreviewSlot, 'id' | 'exerciseId' | 'name'>;

/** The slot with its plan in words, and what Readiness made of it today. */
function previewSlot(
  named: SlotNamed,
  document: SlotDocument,
  { eased }: UpNextContext,
  textOf: (slot: SlotDocument) => string,
): PreviewSlot {
  const planned = textOf(document);
  const now = eased?.get(named.id);
  const plan = now === undefined ? planned : textOf(now);
  return { ...named, plan, asPlanned: plan === planned ? null : planned, document };
}

const WEEK_KIND: Record<string, string> = { intro: t('Intro week'), deload: t('Deload week') };

type Lead = Omit<UpNext, 'also' | 'rest'>;

const WEEKLY_PLAN: HomeLink = { label: t('Weekly plan'), to: '/workouts/plan' };

/** Starting the day the program is up to. */
export const dayStart = (program: ProgramToday): StartRequest => ({
  from: 'day',
  programId: program.program_id,
  week: program.week_number,
  dayId: program.day_id,
});

/** "30 of 32 workouts done": what of the cycle was trained; the rest of it was skipped. */
const doneText = ({ days_done: done, days_total: total }: ProgramToday, context: UpNextContext) =>
  total > 0
    ? t('{done} of {total} workouts done', { done, total })
    : t('Every day of this {unit, select, Cycle{run} other{cycle}} is behind you', {
        unit: context.planUnit,
      });

function programUpNext(program: ProgramToday, context: UpNextContext): Lead {
  if (!program.has_next_day) {
    return {
      eyebrow: t('Program done'),
      title: program.program_name,
      meta: [doneText(program, context)],
      weekNote: null,
      slots: [],
      start: null,
      links: [
        {
          label: t('Look back at the {unit, select, Cycle{run} other{cycle}}', {
            unit: context.planUnit,
          }),
          to: programPlanPath(program.program_id),
        },
      ],
      waiting: null,
      done: { programId: program.program_id, cycle: program.cycle },
      skippable: false,
      programDay: null,
    };
  }
  const week =
    context.weekCount === null
      ? weekName(context.planUnit, program.week_number)
      : t('{unit, select, Cycle{Cycle} other{Week}} {week} of {count}', {
          unit: context.planUnit,
          week: program.week_number,
          count: context.weekCount,
        });
  const percents = percentsBy(program, context);
  const effort = context.effort(program.effort);
  return {
    eyebrow: isWaiting(program) ? waitingText(program) : t('Up next'),
    title: program.day_name ?? program.day_id,
    meta: [program.program_name, week, countOfExercises(program.slots.length)],
    weekNote: WEEK_KIND[program.week_kind ?? ''] ?? null,
    slots: program.slots.map(({ slot_id: id, exercise_id: exerciseId, exercise_name, slot }) =>
      previewSlot(
        { id, exerciseId, name: exercise_name ?? exerciseId ?? t('Exercise') },
        slot as SlotDocument,
        context,
        (each) => describeTargets(each, effort, percents),
      ),
    ),
    start: isWaiting(program) ? null : dayStart(program),
    waiting: waitingOf(program),
    links: [
      {
        label: t('Open day'),
        to: programPlanPath(program.program_id, program.week_number, program.day_id),
      },
    ],
    done: null,
    skippable: !isWaiting(program),
    programDay: context.trains ? { week: program.week_number, dayId: program.day_id } : null,
  };
}

/** What the plan's item is to today: still planned, or behind the lifter. */
const eyebrowOf = (item: HomeItem | undefined): string =>
  item?.status === 'done'
    ? t('Done today')
    : item?.status === 'skipped'
      ? t('Skipped today')
      : t('Planned today');

function routineUpNext(routine: Routine, context: UpNextContext, item?: HomeItem): Lead {
  const slots = (routine.document.slots ?? []) as SlotDocument[];
  const percents = percentsBy(routine, context);
  const effort = context.effort(routine.document.effort);
  return {
    eyebrow: eyebrowOf(item),
    title: routineText(routine.name),
    meta: [countOfExercises(slots.length)],
    weekNote: null,
    slots: slots.map((slot, index) =>
      previewSlot(
        {
          id: String(slot.id ?? index),
          exerciseId: slot.exercise ?? null,
          name: slot.exercise ? context.exerciseName(slot.exercise) : t('Exercise'),
        },
        slot,
        context,
        (each) => describeTargets(each, effort, percents),
      ),
    ),
    start: item && !isOpen(item) ? null : { from: 'routine', routineId: routine.id },
    links: [{ label: t('Open routine'), to: routinePlanPath(routine.id) }],
    done: null,
    waiting: null,
    skippable: false,
    programDay: null,
  };
}

/** What starting an item of today begins; cardio is called as the plan calls it. */
export const homeStart = (item: HomeItem): StartRequest | null =>
  plannedStart(item, item.day, item.document.title ?? null);

/** Today's items, as the weekly plan has them. */
export const itemsOfToday = (plan: TodayPlan, week: WeekPlan | undefined): HomeItem[] =>
  week === undefined
    ? plan.planned_sessions.map((session) => ({ ...session, status: 'today' }))
    : keptItems(week).filter((item) => item.day === plan.day);

/** Still to be trained today. */
const isOpen = (item: HomeItem): boolean => item.status === 'today' && item.kind !== 'rest';

/** The one Home leads with: the first still to be started, else the first of the day. */
export const leadingItem = (items: readonly HomeItem[]): HomeItem | undefined =>
  items.find((item) => isOpen(item) && !item.document.workoutId && homeStart(item) !== null) ??
  items[0];

const NOTHING: Lead = {
  eyebrow: t('Today'),
  title: t('Nothing planned'),
  meta: [],
  weekNote: null,
  slots: [],
  start: null,
  links: [],
  done: null,
  waiting: null,
  skippable: false,
  programDay: null,
};

/** Nothing is planned: a workout made for today, or a plan for the week. */
const nothingPlanned = ({ managed, trains }: UpNextContext): Lead => ({
  ...NOTHING,
  links: [
    ...(trains
      ? [
          { label: t('Smart workout'), to: SMART_PATH, isMain: true },
          { label: t('Cardio'), to: CARDIO_PATH },
        ]
      : []),
    managed ? WEEKLY_PLAN : { ...WEEKLY_PLAN, label: t('Plan the week') },
  ],
});

const routineOf = ({ routines }: Pick<UpNextContext, 'routines'>, id: string | null | undefined) =>
  routines.find((routine) => routine.id === id);

export const namesOf = (context: Pick<UpNextContext, 'routines' | 'catalogue'>): PlanNames => ({
  routineName: (id) => routineOf(context, id)?.name,
  catalogue: context.catalogue,
});

/** Whether the item is the day the program is up to. */
const isNextDay = ({ document: { strength } }: HomeItem, program: ProgramToday): boolean =>
  strength?.source === 'program' &&
  strength.weekNumber === program.week_number &&
  strength.dayId === program.day_id;

/** Where a Smart workout or a cardio session is looked over before it is started. */
const lookedOver = (start: StartRequest | null): HomeLink | null =>
  start?.from === 'smart'
    ? { label: t('See the workout'), to: smartPath(start) }
    : start?.from === 'planned'
      ? { label: t('See the session'), to: CARDIO_PATH }
      : null;

function itemUpNext(item: HomeItem, context: UpNextContext): Lead {
  const planned = routineOf(context, item.document.strength?.routineId);
  if (planned) return routineUpNext(planned, context, item);
  const length = itemLength(item);
  const start = isOpen(item) ? homeStart(item) : null;
  return {
    ...NOTHING,
    eyebrow: eyebrowOf(item),
    title: itemTitle(item, namesOf(context)),
    meta: length === null ? [] : [length],
    start,
    links: [(context.trains && lookedOver(start)) || WEEKLY_PLAN],
  };
}

/** Whether today is the program's: nobody planned its days, so the one up next is today's. */
const isProgramToday = ({ week }: UpNextContext): boolean =>
  week?.is_accepted !== true ||
  week.days.some(({ day, program_day: at }) => day === week.today && at !== null);

/** The training Home leads with, and the item of today it is, if any. */
function leadOf(plan: TodayPlan, items: readonly HomeItem[], context: UpNextContext) {
  const { program } = plan;
  const item = leadingItem(items);
  // Once the week is planned, today is what the plan says, not where the program is.
  const goesByPlan =
    item !== undefined && isOpen(item) && context.week !== undefined && !isProgramToday(context);
  if (program && !(goesByPlan && !isNextDay(item, program))) {
    const own = items.find((other) => isNextDay(other, program));
    return { lead: programUpNext(program, context), item: own };
  }
  if (item) return { lead: itemUpNext(item, context), item };
  const standing = routineOf(context, plan.week_plan.routine_id);
  if (standing) return { lead: routineUpNext(standing, context), item };
  return { lead: nothingPlanned(context), item };
}

/** Nothing to start: how the body recovers and what comes after it. */
function restDay(week: WeekPlan, plan: TodayPlan, context: UpNextContext): UpNext {
  return {
    ...{ ...NOTHING, title: t('Rest day'), links: [WEEKLY_PLAN], also: [] },
    rest: { today: week.today, next: afterToday(week, plan, context) },
  };
}

/** What is trained after today. */
export const afterToday = (
  week: WeekPlan,
  { program, week_plan: { week: standing } }: TodayPlan,
  context: Pick<UpNextContext, 'routines' | 'catalogue'>,
): NextTraining | null => nextTraining(week, { program, standing, names: namesOf(context) });

/** The training Home leads with and what else is left of today. */
export function upNextOf(plan: TodayPlan, context: UpNextContext): UpNext {
  if (context.week && isRestDay(context.week)) return restDay(context.week, plan, context);
  const items = itemsOfToday(plan, context.week);
  const { lead, item } = leadOf(plan, items, context);
  const also = items
    .filter((other) => other !== item && isOpen(other))
    .map((other) => ({
      id: other.id,
      title: itemTitle(other, namesOf(context)),
      length: itemLength(other),
      start: homeStart(other),
    }));
  return { ...lead, also, rest: null };
}

/** Whether a program, the week plan or a session says something about the day. */
export const isDayPlanned = (plan: TodayPlan): boolean =>
  plan.program !== null || plan.planned_sessions.length > 0 || Boolean(plan.week_plan.routine_name);

/** Nothing to train today, from a program or the plan of the week. */
export const isNothingPlanned = (next: UpNext): boolean => next.title === NOTHING.title;

const withReps = (weight: string, reps: number | null) =>
  reps === null ? weight : `${weight} × ${reps}`;

const repsText = (count: number): string => t('{count, plural, other{{count} reps}}', { count });

/** The top set of the exercise's last workout: "35 kg × 10", or null when never trained. */
export function lastTimeOf(history: ExerciseHistory, unit: WeightUnit): string | null {
  const last = history.sessions[0];
  if (!last) return null;
  if (last.topWeight !== null) return withReps(formatWeightOf(last.topWeight, unit), last.topReps);
  if (last.meters !== null) return formatMeters(last.meters);
  if (last.seconds !== null) return formatClock(last.seconds);
  return last.topReps === null ? null : repsText(last.topReps);
}

/** The heaviest set ever with its reps, else the most reps, the longest way or time. */
export function bestOf(history: ExerciseHistory, unit: WeightUnit): string | null {
  // Rep records run from 1 rep up, so the first has the heaviest weight of all, and the last with
  // that weight the most reps done with it.
  const top = history.repRecords[0]?.weight;
  const heaviest = history.repRecords.filter((record) => record.weight === top).at(-1);
  if (heaviest) return withReps(formatWeightOf(heaviest.weight, unit), heaviest.setReps);
  const { heaviestWeight, mostReps, longestMeters, longestSeconds } = history.records;
  if (heaviestWeight) return formatWeightOf(heaviestWeight.value, unit);
  if (longestMeters) return formatMeters(longestMeters.value);
  if (mostReps) return repsText(mostReps.value);
  return longestSeconds ? formatClock(longestSeconds.value) : null;
}

type NewRecord = RecentTraining['latest_records'][number];

/** The set behind a record: "82.5 kg × 6". */
export function recordValue(record: NewRecord, unit: WeightUnit): string {
  if (record.top_weight !== null)
    return withReps(formatWeightOf(record.top_weight, unit), record.top_reps);
  if (record.meters !== null) return formatMeters(record.meters);
  if (record.top_reps !== null) return repsText(record.top_reps);
  return record.seconds === null ? '' : formatClock(record.seconds);
}

/** The kinds as the exercise page names them. */
const RECORD_LABEL: Record<NewRecord['kinds'][number], string> = {
  weight: t('Heaviest'),
  oneRepMax: t('Est. 1RM'),
  reps: t('Most reps'),
  volume: t('Best volume'),
  distance: t('Longest distance'),
  duration: t('Longest time'),
  pace: t('Best pace'),
};

export const recordKinds = (record: NewRecord): string =>
  record.kinds.map((kind) => RECORD_LABEL[kind]).join(', ');
