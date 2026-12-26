import type { TodayPlan, WeekPlan, WeekPlanItem } from '../../api/types';
import { TYPE_LABEL } from '../../cardio/labels';
import { formatMinutes } from '../../lib/format';
import { plannedName, type PlanNames } from '../../programs/plannedName';
import { statusText } from '../../programs/plannedStatus';
import { planText } from '../../text/planTexts';
import { t, tc } from '../../text/text';

/** What Home reads of an item of the weekly plan. */
export type HomeItem = Pick<WeekPlanItem, 'id' | 'day' | 'kind' | 'document' | 'status'>;

export interface WeekEntry {
  id: string;
  title: string;
  detail: string | null;
  state: 'done' | 'running' | 'next' | 'planned' | 'rest';
  to: string | null;
}

export interface WeekColumn {
  day: string;
  isToday: boolean;
  entries: WeekEntry[];
}

export interface WeekSource extends PlanNames {
  days: readonly string[];
  today: string;
  /** Workouts of the log with their local day and title, the latest first. */
  workouts: readonly { id: string; day: string; title: string; finished: boolean }[];
  /** The items kept for the week: what the planner only offers is for the weekly plan. */
  items: readonly HomeItem[];
  /** The days of the followed program in a week without a plan, by calendar day. */
  programDays: ReadonlyMap<string, string>;
  /** The standing week: a routine per day. */
  standing: TodayPlan['week_plan']['week'];
  /** A program is followed: it takes the place of the standing week. */
  hasProgram: boolean;
}

/** The items of the week kept by the lifter or their coach. */
export const keptItems = (week: WeekPlan | undefined): HomeItem[] =>
  (week?.days ?? []).flatMap(({ items }) => items.filter((item) => !item.is_proposed));

/** The program's days of the week by calendar day, by name. */
export const programDaysOf = (week: WeekPlan | undefined): Map<string, string> =>
  new Map(
    (week?.days ?? []).flatMap(({ day, program_day: at }) =>
      at ? [[day, planText(at.name)] as const] : [],
    ),
  );

const KIND_TITLE: Record<HomeItem['kind'], string> = {
  strength: t('Strength'),
  cardio: t('Cardio'),
  rest: tc('day', 'Rest'),
};

/** The name of an item, as the weekly plan has it: cardio without one is called by its type. */
export function itemTitle({ document, kind }: HomeItem, names: PlanNames): string {
  const type = document.cardio?.type as keyof typeof TYPE_LABEL | undefined;
  return plannedName(document, names) ?? (type && TYPE_LABEL[type]) ?? KIND_TITLE[kind];
}

export const itemLength = ({ document: { minutes } }: HomeItem): string | null =>
  minutes === undefined ? null : formatMinutes(minutes);

function doneEntries(source: WeekSource, day: string): WeekEntry[] {
  return source.workouts
    .filter((workout) => workout.day === day)
    .map((workout) => ({
      id: workout.id,
      title: workout.title,
      detail: workout.finished ? null : t('In progress'),
      state: workout.finished ? ('done' as const) : ('running' as const),
      to: `/progress/history/${encodeURIComponent(workout.id)}`,
    }))
    .reverse();
}

/** Whether both are the same day, one of them maybe still by the name it is stored under. */
const sameName = (a: string, b: string) => {
  const [one, other] = [a, b].map((name) => planText(name.trim()).toLowerCase());
  return one === other;
};

function itemEntry(item: HomeItem, source: WeekSource): WeekEntry {
  const entry = { id: item.id, title: itemTitle(item, source), to: null };
  if (item.kind === 'rest') return { ...entry, detail: null, state: 'rest' };
  if (item.status === 'done') return { ...entry, detail: null, state: 'done' };
  return { ...entry, detail: statusText(item) ?? itemLength(item), state: 'planned' };
}

/** What the day still plans: an item trained that day shows as its workout only. */
function itemEntries(source: WeekSource, day: string): WeekEntry[] {
  const logged = new Set(source.workouts.map((workout) => workout.id));
  const trained = source.workouts.filter((workout) => workout.day === day);
  return source.items
    .filter((item) => item.day === day)
    .filter(({ document }) => !document.workoutId || !logged.has(document.workoutId))
    .filter(({ status }) => status !== 'done' || trained.length === 0)
    .map((item) => itemEntry(item, source))
    .filter((entry) => !trained.some((workout) => sameName(workout.title, entry.title)));
}

/** The program's day, unless it is the one being trained right now. */
function programEntry(source: WeekSource, day: string): WeekEntry[] {
  const { programDays, today, workouts } = source;
  const title = programDays.get(day);
  const isRunning = workouts.some(
    (workout) => workout.day === day && !workout.finished && sameName(workout.title, title ?? ''),
  );
  if (title === undefined || isRunning) return [];
  const isNext = day === today;
  return [
    {
      id: `program:${day}`,
      title,
      detail: isNext ? t('Up next') : null,
      state: isNext ? 'next' : 'planned',
      to: null,
    },
  ];
}

/** The week of routines, which a program being followed takes the place of. */
function standingEntry(source: WeekSource, day: string): WeekEntry[] {
  if (source.hasProgram) return [];
  const id = source.standing.find((entry) => entry.day === day)?.routine_id;
  const title = id && source.routineName(id);
  return title ? [{ id: `standing:${day}`, title, detail: null, state: 'planned', to: null }] : [];
}

/** The seven days of the week: what was trained, and what is still planned. */
export function weekColumns(source: WeekSource): WeekColumn[] {
  return source.days.map((day) => {
    const done = doneEntries(source, day);
    const own = [...done, ...programEntry(source, day), ...itemEntries(source, day)];
    return {
      day,
      isToday: day === source.today,
      entries: own.length > 0 ? own : standingEntry(source, day),
    };
  });
}
