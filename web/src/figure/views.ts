import type { MuscleRow } from '../api/types';
import { formatDay, formatNumber } from '../lib/format';
import { isComparable, openEnd } from '../stats/period';
import { amountChange, daysAgo, muscleName, MUSCLE_STATUS, recoveryText } from '../stats/words';
import type { Opens, TipText } from '../ui/charts/ChartParts';
import { aimText, GOAL_VIEW, outlookWords, type Outlook } from './aim';
import { girthState } from './girths';
import { strengthReason } from './strengthReason';
import {
  ABOVE,
  BARE,
  BELOW,
  decidedBy,
  FAR_ABOVE,
  FAR_BELOW,
  girthRows,
  lastTrained,
  liftsChange,
  mix,
  neverText,
  NONE,
  rangeRows,
  row,
  setsAWeek,
  statesBy,
  strengthRow,
  WITHIN,
  type FigureView,
  type ViewFacts,
} from './viewParts';
import { t } from '../text/text';

type LoadState = NonNullable<MuscleRow['load']>['state'];

/** What the colours of the figure can mean. Each view names the state of a muscle in words too. */

const SET_STATES: Record<LoadState | 'noRange' | 'tooSoon', [label: string, color: string]> = {
  farBelow: [t('Far below the range'), FAR_BELOW],
  below: [t('Below the range'), BELOW],
  within: [t('In the range'), WITHIN],
  above: [t('Above the range'), ABOVE],
  farAbove: [t('Far above the range'), FAR_ABOVE],
  noRange: [t('No range'), NONE],
  tooSoon: [t('The week still runs'), NONE],
};

/** A part of the back is judged by the sets of the whole of it. */
const BACK_STATES: Record<LoadState, string> = {
  farBelow: t('Back: far below'),
  below: t('Back: below'),
  within: t('Back: in the range'),
  above: t('Back: above'),
  farAbove: t('Back: far above'),
};

/** The sets of the whole weeks against the range of the goal and level. */
function setsView({ data }: ViewFacts): FigureView {
  const { list, of } = statesBy(SET_STATES);
  const compares = isComparable(data.period);
  const aim = aimText(data.aim);
  const isOver = openEnd(data.period) === '';
  const mean = ({ graded_as: graded, load, now }: MuscleRow) => {
    if (!load) return [];
    const isWhole = graded === 'Back';
    if (!isWhole && Math.abs(load.sets_per_week - now.sets_per_week) < 0.05) return [];
    const name = isWhole
      ? t('The whole back')
      : t('{count, plural, one{In {count} whole week} other{In {count} whole weeks}}', {
          count: load.weeks,
        });
    return [row(name, t('{sets} a week', { sets: formatNumber(load.sets_per_week) }))];
  };
  return {
    key: 'sets',
    label: t('Sets'),
    about: isOver
      ? t('Sets a week against the range for {aim}.', { aim })
      : t('Sets a week against the range for {aim}. The running week is left out.', { aim }),
    states: list,
    stateOf: ({ range, load }) =>
      of(range === null ? 'noRange' : load === null ? 'tooSoon' : load.state),
    rowsOf: (entry) => [
      setsAWeek(entry, compares),
      ...mean(entry),
      ...rangeRows(entry),
      lastTrained(entry),
    ],
    // Its own sets may be in the range while the back as a whole is not.
    textOf: (entry) => {
      const { graded_as: graded, range, load } = entry;
      if (graded === 'Back' && load) return BACK_STATES[load.state];
      const key = range === null ? 'noRange' : load === null ? 'tooSoon' : load.state;
      const state = of(key).label;
      const sets = decidedBy(entry);
      return sets === null ? state : t('{state} at {sets}', { state, sets });
    },
    noteOf: ({ range, now }) =>
      range === null && now.sets_per_week > 0
        ? t('Mostly worked along the way, so no range is set for it.')
        : undefined,
  };
}

const OUTLOOK_COLORS: readonly [Outlook, string][] = [
  ['met', WITHIN],
  ['standing', FAR_BELOW],
  ['under', BELOW],
  ['over', ABOVE],
  ['falling', FAR_ABOVE],
  ['unknown', NONE],
  ['untrained', BARE],
];

/** Whether a muscle gets what the goal needs. */
function goalView(facts: ViewFacts): FigureView {
  const { goal } = facts.data.aim;
  const states = OUTLOOK_COLORS.map(([key, color]) => ({
    key,
    label: outlookWords(goal, key).label,
    color,
  }));
  return {
    key: 'goal',
    ...GOAL_VIEW[goal],
    states,
    stateOf: ({ recent }) =>
      states.find(({ key }) => key === recent.outlook) ?? { key: '', label: '', color: NONE },
    rowsOf: (entry) => [
      row(
        entry.graded_as === 'Back' ? t('Sets a week, whole back') : t('Sets a week'),
        formatNumber(entry.recent.sets_per_week),
      ),
      ...rangeRows(entry),
      strengthRow(entry),
      ...girthRows(entry, facts),
    ],
    noteOf: ({ recent }) => outlookWords(goal, recent.outlook).why,
  };
}

/** How the lifts of a muscle moved, whatever its sets. */
function strengthView({ data, units }: ViewFacts): FigureView {
  const { list, of } = statesBy({
    progressing: [t('Progressing'), WITHIN],
    holding: [t('Holding'), BELOW],
    stagnating: [t('Stagnating'), ABOVE],
    declining: [t('Declining'), FAR_ABOVE],
    notEnoughData: [t('Not enough data'), NONE],
    none: [t('No lift of its own'), BARE],
  });
  return {
    key: 'strength',
    label: t('Strength'),
    about: t('Estimated 1RM of its lifts, the last 4 weeks against the 4 before.'),
    states: list,
    stateOf: ({ progress }) => of(progress?.status ?? 'none'),
    textOf: ({ progress }) =>
      progress === null
        ? of('none').label
        : [
            MUSCLE_STATUS[progress.status].label,
            progress.change !== null && liftsChange(progress.change),
          ]
            .filter(Boolean)
            .join(' '),
    reasonOf: ({ progress }) => strengthReason(progress, units),
    rankOf: ({ progress }) => progress?.change ?? null,
    rowsOf: (entry) => [
      strengthRow(entry),
      setsAWeek(entry, isComparable(data.period)),
      lastTrained(entry),
    ],
  };
}

/** The app's stops of `freshnessColor`, without the green a red-blind eye takes for the red. */
const FRESH_STOPS: readonly [number, string][] = [
  [0, FAR_ABOVE],
  [0.4, ABOVE],
  [0.75, mix(WITHIN, 45, BARE)],
  [1, WITHIN],
];

export function freshnessColor(freshness: number): string {
  const at = Math.min(1, Math.max(0, freshness));
  const next = Math.max(
    1,
    FRESH_STOPS.findIndex(([stop]) => at <= stop),
  );
  const [from, low] = FRESH_STOPS[next - 1] ?? [0, FAR_ABOVE];
  const [to, high] = FRESH_STOPS[next] ?? [1, WITHIN];
  return mix(high, Math.round(((at - from) / (to - from)) * 100), low);
}

function recoveryView(): FigureView {
  const labelOf = (entry: MuscleRow) =>
    entry.last_trained_on === null && entry.recovery.is_ready
      ? neverText(entry)
      : recoveryText(entry.recovery).label;
  return {
    key: 'recovery',
    label: t('Recovery'),
    about: t('How rested each muscle is right now.'),
    states: [],
    scale: { from: t('Tired'), to: t('Fresh'), colors: FRESH_STOPS.map(([, color]) => color) },
    stateOf: (entry) => ({
      key: 'recovery',
      label: labelOf(entry),
      color: freshnessColor(entry.recovery.freshness),
    }),
    rankOf: (entry) => entry.recovery.freshness,
    rowsOf: (entry) => [
      row(t('Recovered'), `${Math.round(entry.recovery.freshness * 100)}%`),
      lastTrained(entry),
    ],
  };
}

/** Up to how many days each step of "last trained" reaches. */
const LAST_STEPS = [
  { key: 'd3', most: 3 },
  { key: 'd7', most: 7 },
  { key: 'd13', most: 13 },
  { key: 'd14', most: Infinity },
] as const;

export const lastStep = (days: number | null) =>
  days === null ? 'never' : (LAST_STEPS.find(({ most }) => days <= most)?.key ?? 'd14');

function lastView(): FigureView {
  const { list, of } = statesBy({
    d3: [t('Last 3 days'), WITHIN],
    d7: [t('4 to 7 days ago'), mix(WITHIN, 62, BARE)],
    d13: [t('8 to 13 days ago'), mix(WITHIN, 28, BARE)],
    d14: [t('2 weeks ago or more'), ABOVE],
    never: [t('Never'), NONE],
  });
  return {
    key: 'last',
    label: t('Last trained'),
    about: t('Days since the last day with a whole set of each muscle.'),
    states: list,
    stateOf: ({ days_since: days }) => of(lastStep(days)),
    textOf: (entry) => (entry.days_since === null ? neverText(entry) : daysAgo(entry.days_since)),
    rankOf: ({ days_since: days }) => (days === null ? null : -days),
    rowsOf: ({ last_trained_on: day, now }) => [
      ...(day === null ? [] : [row(t('Last day'), formatDay(day))]),
      row(t('Times a week'), formatNumber(now.days_per_week)),
    ],
  };
}

/** How a muscle's sets stand to the program's: a tenth either way is as planned. */
export function planState(planned: number, done: number) {
  if (planned <= 0) return done > 0 ? 'more' : 'none';
  const share = done / planned;
  if (share < 0.5) return 'farBehind';
  if (share < 0.9) return 'behind';
  return share > 1.1 ? 'more' : 'asPlanned';
}

/** The weeks of the program behind, or its running one while there is none. */
function programView({ data: { plan, run } }: ViewFacts): FigureView | null {
  const muscles = new Map((plan ?? run)?.muscles.map((entry) => [entry.muscle, entry]));
  if (muscles.size === 0) return null;
  const { list, of } = statesBy({
    farBehind: [t('Under half of it'), FAR_BELOW],
    behind: [t('Less than planned'), BELOW],
    asPlanned: [t('As planned'), WITHIN],
    more: [t('More than planned'), ABOVE],
    none: [t('Not in the program'), BARE],
  });
  const planOf = ({ muscle }: MuscleRow) => muscles.get(muscle) ?? { planned: 0, done: 0 };
  return {
    key: 'program',
    label: t('Program'),
    about: plan
      ? t(
          '{count, plural, one{Sets done against the program, a week on average over {count} program week.} other{Sets done against the program, a week on average over {count} program weeks.}}',
          { count: plan.weeks },
        )
      : t('Sets done against the program, week {week} so far.', { week: run?.week }),
    states: list,
    stateOf: (entry) => of(planState(planOf(entry).planned, planOf(entry).done)),
    textOf: (entry) => {
      const { planned, done } = planOf(entry);
      return planned === 0 && done === 0
        ? '\u2013'
        : t('{done} of {planned}', { done: formatNumber(done), planned: formatNumber(planned) });
    },
    rankOf: (entry) =>
      planOf(entry).planned > 0 ? planOf(entry).done / planOf(entry).planned : null,
    rowsOf: (entry) => {
      const { planned, done } = planOf(entry);
      return [
        row(t('Planned'), formatNumber(planned)),
        row(t('Done'), formatNumber(done), amountChange(done - planned)),
      ];
    },
  };
}

/** The tape around the muscle, for a lifter who measures. */
function sizeView(facts: ViewFacts): FigureView | null {
  const { girths } = facts;
  if (girths.size === 0) return null;
  const { list, of } = statesBy({
    more: [t('Bigger'), WITHIN],
    same: [t('Same, within 0.5 cm'), NONE],
    less: [t('Smaller'), BELOW],
    none: [t('Not measured'), BARE],
  });
  return {
    key: 'size',
    label: t('Circumference'),
    about: t(
      'Your measurements over this period. The tape goes round fat as well as muscle, and round more than one muscle.',
    ),
    states: list,
    stateOf: ({ muscle }) => of(girthState(girths.get(muscle)) ?? 'none'),
    textOf: (entry) =>
      girthRows(entry, facts)
        .map(({ value }) => value)
        .join(', ') || of('none').label,
    rankOf: ({ muscle }) => {
      const own = girths.get(muscle) ?? [];
      return own.length === 0
        ? null
        : own.reduce((sum, { change }) => sum + change, 0) / own.length;
    },
    rowsOf: (entry) => [
      ...girthRows(entry, facts),
      setsAWeek(entry, isComparable(facts.data.period)),
    ],
  };
}

/** Every view there is data for. */
export const viewsOf = (facts: ViewFacts): FigureView[] =>
  [
    setsView(facts),
    goalView(facts),
    strengthView(facts),
    recoveryView(),
    lastView(),
    programView(facts),
    sizeView(facts),
  ].filter((view) => view !== null);

/** What the box says of a muscle: its state in the view first, then the numbers behind it. */
export function viewTip(view: FigureView, entry: MuscleRow, opens: Opens | undefined): TipText {
  const { color, label } = view.stateOf(entry);
  return {
    title: muscleName(entry.muscle),
    rows: [{ name: view.label, color, value: label }, ...view.rowsOf(entry)],
    note: (view.noteOf ?? view.reasonOf)?.(entry),
    opens,
  };
}

/** The words of a view on a muscle in the table. */
export const stateText = (view: FigureView, entry: MuscleRow): string =>
  view.textOf?.(entry) ?? view.stateOf(entry).label;

export function stateRank(view: FigureView, entry: MuscleRow): number | null {
  if (view.rankOf) return view.rankOf(entry);
  const at = view.states.findIndex(({ key }) => key === view.stateOf(entry).key);
  return at === -1 ? null : -at;
}

/** The states some muscle is in, with how many are; a state nobody is in needs no colour. */
export function legendOf(view: FigureView, muscles: readonly MuscleRow[]) {
  return view.states
    .map((state) => ({
      ...state,
      count: muscles.filter((entry) => view.stateOf(entry).key === state.key).length,
    }))
    .filter(({ count }) => count > 0);
}
