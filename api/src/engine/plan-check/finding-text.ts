import {
  besideBand,
  CHECK_STATUSES,
  type Band,
  type CheckKind,
  type CheckStatus,
  type Finding,
  type FixHint,
  type RepBand,
} from './finding.js';
import type { BalanceSide, KeyLift, MovementPattern } from './patterns.js';
import { countsOf, type PlanCheck } from './plan-check.js';
import { planStandardFor } from './standards.js';

/**
 * A plan check in the app's words (`app/lib/features/program/analysis/finding_text.dart`,
 * `analysis_text.dart` and the English `an…` strings of the app). The app is the reference; every
 * sentence of the shared cases in `fixtures/plan-check.json` must be the same.
 */

/** Whole or halves. */
const halves = (value: number): number => Math.round(value * 2) / 2;
const plural = (count: number, one: string): string => `${count} ${count === 1 ? one : `${one}s`}`;
const counted = (value: number, one: string): string => plural(halves(value), one);

export const numberText = (value: number): string => String(halves(value));
export const setsText = (value: number): string => counted(value, 'set');
/** The sets a finding is about, said beside what they are held to. */
const foundSets = ({ value, target }: Finding): string => plural(besideBand(value, target), 'set');
const daysText = (value: number): string => counted(value, 'day');
const minutesText = (value: number): string => `${Math.round(value)} min`;
const percentText = (share: number): string => `${Math.round(share * 100)}%`;

/** `Side Delts` as the app writes it: `Side delts`. */
export const muscleText = (muscle: string): string =>
  `${muscle.slice(0, 1)}${muscle.slice(1).toLowerCase()}`;

export const CHECK_NAMES: Readonly<Record<CheckKind, string>> = {
  keyLift: 'Main lifts',
  muscleVolume: 'Weekly sets',
  muscleFrequency: 'Training days per muscle',
  movementPatterns: 'Movement patterns',
  pushPullBalance: 'Push and pull',
  quadHingeBalance: 'Legs: knees and hips',
  repRangeMix: 'Rep ranges',
  backToBack: 'Days in a row',
  sessionMuscleSets: 'Sets per muscle per session',
  sessionWorkload: 'Session size',
  sessionTime: 'Session time',
  progression: 'Progression',
  deload: 'Lighter weeks',
  effortTargets: 'Effort targets',
};

export const PATTERN_NAMES: Readonly<Record<MovementPattern, string>> = {
  squat: 'Squat',
  hinge: 'Hip hinge',
  horizontalPush: 'Horizontal push',
  verticalPush: 'Overhead push',
  horizontalPull: 'Row',
  verticalPull: 'Vertical pull',
};

const LIFT_NAMES: Readonly<Record<KeyLift, string>> = {
  squat: 'Squat',
  benchPress: 'Bench press',
  deadlift: 'Deadlift',
  overheadPress: 'Overhead press',
};

const FIX_PATTERN: Readonly<Record<MovementPattern, string>> = {
  squat: 'Add a squat, leg press or lunge.',
  hinge: 'Add a Romanian deadlift, hip thrust or back extension.',
  horizontalPush: 'Add a bench press, push-up or chest press.',
  verticalPush: 'Add an overhead press.',
  horizontalPull: 'Add a row.',
  verticalPull: 'Add a pull-up or pulldown.',
};

const FIX_SIDE: Readonly<Record<BalanceSide, string>> = {
  push: 'presses or push-ups',
  pull: 'rows or pulldowns',
  quad: 'squats, lunges or leg extensions',
  hinge: 'hinges or leg curls',
};

const FIX_REPS: Readonly<Record<RepBand, string>> = {
  heavy: 'Make some sets of the big lifts heavy: 1–5 reps.',
  moderate: 'Move some sets to 6–12 reps.',
  light: 'Add some lighter sets of 13–20 reps.',
};

/** A finding in words: what was found, why it matters and what would help. */
export interface FindingText {
  title: string;
  body: string;
  fix: string | null;
}

export interface CheckWords {
  describe(finding: Finding): FindingText;
  /** `In weeks 1–3, 5`; null outside a program of several weeks, and for the plan as a whole. */
  weeks(finding: Finding): string | null;
}

/** `1–3, 5` for weeks 1, 2, 3 and 5. */
function weekRanges(weeks: readonly number[]): string {
  const ranges: [number, number][] = [];
  for (const week of weeks) {
    const last = ranges.at(-1);
    if (last !== undefined && last[1] === week - 1) last[1] = week;
    else ranges.push([week, week]);
  }
  return ranges.map(([from, to]) => (from === to ? `${from}` : `${from}–${to}`)).join(', ');
}

/** The week a finding's days are named by: its own, or the typical one. */
function dayNamer(check: PlanCheck): (finding: Finding, dayId: string | null) => string {
  return ({ week }, dayId) => {
    const own = week === null ? undefined : check.weeks[week - 1];
    const days = (own ?? check.weeks[check.typicalWeek])?.tally.week.days ?? [];
    return days.find((day) => day.id === dayId)?.name ?? dayId ?? '';
  };
}

const lower = (text: string): string => text.toLowerCase();
const range = (band: Band | null): string =>
  `${numberText(band?.min ?? 0)}–${numberText(band?.max ?? 0)}`;

function repsTitle({ deviation, value }: Finding): string {
  if (deviation === 'high') return `${percentText(value)} of sets are 1–5 reps`;
  if (deviation === 'missing') return 'No heavy sets on the big lifts';
  return `${percentText(value)} heavy sets on the big lifts`;
}

function liftTitle(found: Finding): string {
  const { lift, deviation } = found;
  const name = lift === null ? '' : LIFT_NAMES[lift];
  if (deviation === 'missing') return `No ${lower(name)}`;
  return `${name}: ${foundSets(found)} on ${daysText(found.secondValue ?? 0)} a week`;
}

type Say = (f: Finding, day: (id: string | null) => string) => string;

const muscleOf = ({ muscle }: Finding): string => (muscle === null ? '' : muscleText(muscle));

const TITLES: Readonly<Record<CheckKind, Say>> = {
  keyLift: liftTitle,
  muscleVolume: (f) => `${muscleOf(f)}: ${foundSets(f)} a week`,
  muscleFrequency: (f) => `${muscleOf(f)}: ${daysText(f.value)} a week`,
  movementPatterns: (f) => `No ${f.pattern === null ? '' : lower(PATTERN_NAMES[f.pattern])}`,
  pushPullBalance: (f) => `Push ${setsText(f.value)} · pull ${setsText(f.secondValue ?? 0)} a week`,
  quadHingeBalance: (f) =>
    `Knees ${setsText(f.value)} · hips ${setsText(f.secondValue ?? 0)} a week`,
  repRangeMix: repsTitle,
  backToBack: (f, day) =>
    day(f.dayId) === day(f.otherDayId)
      ? `${muscleOf(f)} on ${day(f.dayId)}, two days in a row`
      : `${muscleOf(f)} on ${day(f.dayId)} and ${day(f.otherDayId)}`,
  sessionMuscleSets: (f, day) => `${muscleOf(f)}: ${foundSets(f)} on ${day(f.dayId)}`,
  sessionWorkload: (f, day) => `${day(f.dayId)}: ${foundSets(f)}`,
  sessionTime: (f, day) => `${day(f.dayId)}: about ${minutesText(f.value)}`,
  progression: () => 'Every week is the same',
  deload: (f) =>
    f.deviation === 'missing'
      ? `${numberText(f.value)} weeks without a lighter week`
      : `Week ${f.weeks[0] ?? ''} is barely lighter`,
  effortTargets: () => 'No effort targets',
};

function volumeBody({ deviation, target }: Finding): string {
  if (deviation === 'missing') return 'Nothing in the plan trains it directly.';
  const suits = `the ${range(target)} sets a week that suit your goal.`;
  return deviation === 'high'
    ? `Above ${suits} More rarely adds growth and costs recovery.`
    : `Below ${suits} Growth keeps rising with weekly sets up to about there.`;
}

const most = ({ target }: Finding): number => target?.max ?? 0;

const BODIES: Readonly<Record<CheckKind, (f: Finding, check: PlanCheck) => string>> = {
  keyLift: (f, { settings }) => {
    if (f.deviation === 'missing')
      return 'To get stronger at a lift, the plan needs to practise it.';
    const { sets, days } = planStandardFor(settings).keyLifts ?? { sets: 0, days: 0 };
    return `Strength rises with about ${setsText(sets)} a week of the lift, spread over ${daysText(days)} or more.`;
  },
  muscleVolume: volumeBody,
  muscleFrequency: (f) =>
    `Spread over at least ${daysText(f.target?.min ?? 2)} a week, the same sets count for more.`,
  movementPatterns: () => 'A plan that covers the basic movements trains the body evenly.',
  pushPullBalance: () => 'A common guideline is about as much pulling as pushing.',
  quadHingeBalance: () =>
    'A common guideline keeps hip work (hinges, leg curls) close to knee work (squats, lunges, leg extensions).',
  repRangeMix: ({ deviation }) =>
    deviation === 'high'
      ? 'For your goal most sets do best at 6 reps or more. Very heavy sets cost more recovery for the same growth.'
      : 'Strength grows most from practising heavy sets of 1–5 reps on the lifts you want to get stronger at.',
  backToBack: (f) =>
    `${setsText(f.value)} and ${setsText(f.secondValue ?? 0)} on days in a row leave it little time to recover.`,
  sessionMuscleSets: (f) =>
    `Past about ${setsText(most(f))} for one muscle in a session, more sets add little.`,
  sessionWorkload: (f) =>
    `Past about ${setsText(most(f))} in a session, focus and effort fade in the last ones.`,
  sessionTime: (f) => `Longer than the ${minutesText(most(f))} you have for a session.`,
  progression: () =>
    'Nothing changes from week to week and no progression rule is set, so the plan never says when to add weight or reps.',
  deload: (f) =>
    f.deviation === 'missing'
      ? 'A lighter week now and then lets fatigue clear, so the hard weeks keep paying off.'
      : `It keeps ${percentText(f.value)} of a normal week's sets at the same effort.`,
  effortTargets: () =>
    "No set says how hard to go, so the weeks can't say when to push and when to ease off.",
};

/** What the fixes name: the day, and the exercise. */
interface Names {
  day(id: string): string;
  exercise(id: string): string;
}

type FixOf<K extends FixHint['kind']> = Extract<FixHint, { kind: K }>;

const FIXES: { [K in FixHint['kind']]: (fix: FixOf<K>, names: Names) => string } = {
  addMuscleSets: (f) => `Add about ${setsText(f.sets)} for ${muscleText(f.muscle)} a week.`,
  removeMuscleSets: (f) => `Take out about ${setsText(f.sets)} for ${muscleText(f.muscle)} a week.`,
  spreadMuscle: (f) =>
    `Train ${muscleText(f.muscle)} on ${daysText(f.days)} a week: move some of its sets to another day.`,
  moveSetsToAnotherDay: (f, { day }) =>
    `Move about ${setsText(f.sets)} for ${muscleText(f.muscle)} from ${day(f.dayId)} to another day.`,
  spaceDaysApart: (f, { day }) => {
    const [first, next] = [day(f.firstDayId), day(f.nextDayId)];
    const days = first === next ? `one ${first} and the next` : `${first} and ${next}`;
    return `Put a rest day between ${days}, or move the ${muscleText(f.muscle)} work off one of them.`;
  },
  addPattern: (f) => FIX_PATTERN[f.pattern],
  addBalanceSets: (f) => `Add about ${setsText(f.sets)} of ${FIX_SIDE[f.side]} a week.`,
  addRepBand: (f) => FIX_REPS[f.band],
  trimSets: (f, { day }) =>
    `Trim about ${setsText(f.sets)} from ${day(f.dayId)}, or split it over two days.`,
  trimMinutes: (f, { day }) =>
    `Trim about ${minutesText(f.minutes)} from ${day(f.dayId)}: fewer sets or shorter rests.`,
  addKeyLift: (f) =>
    `Add ${f.lift === 'overheadPress' ? 'an' : 'a'} ${lower(LIFT_NAMES[f.lift])} or a close variation.`,
  addKeyLiftSets: (f, { exercise }) =>
    `Build ${exercise(f.exerciseId)} up to about ${setsText(f.sets)} a week.`,
  addKeyLiftDays: (f, { exercise }) =>
    `Train ${exercise(f.exerciseId)} on ${daysText(f.days)} a week.`,
  addProgression: () => 'Set a progression rule, or make later weeks a little harder.',
  addDeloadWeek: (f) => `Plan a lighter week about every ${f.everyWeeks} weeks.`,
  lightenDeload: (f) =>
    `In week ${f.weekNumber}, cut sets by about a third or stop further from failure.`,
  setEffortTargets: () => 'Set reps in reserve on the main work sets.',
};

/** The table has a sentence for each kind; the kind of the hint picks the one that reads it. */
const fixText = <K extends FixHint['kind']>(fix: FixOf<K>, names: Names): string =>
  (FIXES[fix.kind as K] as (fix: FixOf<K>, names: Names) => string)(fix, names);

function weeksText({ weeks }: Finding, check: PlanCheck): string | null {
  const total = check.weeks.length;
  if (!check.isProgram || total < 2 || weeks.length === 0) return null;
  if (weeks.length === total) return 'In every week';
  return weeks.length === 1 ? `In week ${weeks[0]}` : `In weeks ${weekRanges(weeks)}`;
}

/** The words of a check, for exercises called as `exerciseName` says. */
export function wordsOf(check: PlanCheck, exerciseName: (id: string) => string): CheckWords {
  const dayName = dayNamer(check);
  return {
    describe(found) {
      if (found.status === 'onTarget')
        return { title: CHECK_NAMES[found.kind], body: 'Nothing to change here.', fix: null };
      const day = (id: string | null) => dayName(found, id);
      return {
        title: TITLES[found.kind](found, day),
        body: BODIES[found.kind](found, check),
        fix: found.fix === null ? null : fixText(found.fix, { day, exercise: exerciseName }),
      };
    },
    weeks: (found) => weeksText(found, check),
  };
}

const COUNT_WORDS: Readonly<Record<CheckStatus, string>> = {
  onTarget: 'on target',
  worthALook: 'worth a look',
  holdingBack: 'holding you back',
};

/** `7 on target · 2 worth a look · 1 holding you back`, counts of none left out. */
export function countsText(findings: readonly Finding[]): string {
  const counts = countsOf(findings);
  return CHECK_STATUSES.map((status) => ({ status, count: counts[status] }))
    .filter(({ count }) => count > 0)
    .map(({ status, count }) => `${count} ${COUNT_WORDS[status]}`)
    .join(' · ');
}
