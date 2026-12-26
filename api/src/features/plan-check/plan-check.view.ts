import {
  isGuideline,
  worstOf,
  type Cause,
  type CheckKind,
  type CheckStatus,
  type Finding,
} from '../../engine/plan-check/finding.js';
import {
  CHECK_NAMES,
  PATTERN_NAMES,
  wordsOf,
  type CheckWords,
} from '../../engine/plan-check/finding-text.js';
import {
  BALANCES,
  balanceSets,
  patternSets,
  repMixOf,
} from '../../engine/plan-check/pattern-checks.js';
import {
  countsOf,
  isEmptyCheck,
  issuesOf,
  statusesOf,
  type PlanCheck,
  type WeekCheck,
} from '../../engine/plan-check/plan-check.js';
import {
  GRADED_MUSCLES,
  planStandardFor,
  weeklyBandOf,
  type CheckSettings,
} from '../../engine/plan-check/standards.js';
import {
  causesOf,
  musclesOfWeek,
  setsOnDay,
  slotsOfWeek,
  unclassified,
  weeklySets,
  type DayTally,
} from '../../engine/plan-check/tally.js';
import { checkId, patternId, statusId, type PlanCheckView } from './plan-check.schemas.js';

/** A plan check as the API gives it. */

type View<K extends keyof PlanCheckView> = PlanCheckView[K];
type WeekView = View<'weeks'>[number];

/** What the check itself does not know. */
interface Known {
  /** The name of an exercise. */
  nameOf: (exerciseId: string) => string;
  /** The routine of a day outside a program. */
  routineOf: (dayId: string) => string | null;
}

const rounded = (value: number): number => Math.round(value * 100) / 100;

const causeView = ({ dayId, slotId, exerciseId, sets }: Cause) => ({
  day_id: dayId,
  slot_id: slotId,
  exercise_id: exerciseId,
  sets: rounded(sets),
});

function findingView(found: Finding, words: CheckWords): View<'findings'>[number] {
  const { title, body, fix } = words.describe(found);
  return {
    check: checkId(found.kind),
    name: CHECK_NAMES[found.kind],
    status: statusId(found.status),
    is_guideline: isGuideline(found.kind),
    ...{ title, text: body, fix },
    weeks: words.weeks(found),
    week: found.week ?? found.weeks[0] ?? null,
    muscle: found.muscle,
    day_id: found.dayId,
    other_day_id: found.otherDayId,
    causes: found.causes.map(causeView),
  };
}

const worstWhere = (week: WeekCheck, isAbout: (f: Finding) => boolean): CheckStatus =>
  worstOf(week.findings.filter(isAbout).map((f) => f.status));

const VOLUME: readonly CheckKind[] = ['muscleVolume', 'sessionMuscleSets'];

/** The graded muscles, then the others with work; the whole back stands in for its parts. */
function musclesView(week: WeekCheck, settings: CheckSettings): WeekView['muscles'] {
  const { tally } = week;
  const { isSession } = tally.week;
  const others = musclesOfWeek(tally).filter((muscle) => !GRADED_MUSCLES.includes(muscle));
  const bandOf = (muscle: string) =>
    isSession
      ? { min: 0, max: planStandardFor(settings).sessionMuscleCap }
      : weeklyBandOf(muscle, settings);
  return [...GRADED_MUSCLES, ...others].map((muscle) => {
    const isGraded = GRADED_MUSCLES.includes(muscle);
    const { min, max } = isGraded ? bandOf(muscle) : { min: null, max: null };
    const status = worstWhere(week, (f) => f.muscle === muscle && VOLUME.includes(f.kind));
    return {
      ...{ muscle, min, max },
      sets: rounded(weeklySets(tally, muscle)),
      status: isGraded ? statusId(status) : null,
      causes: causesOf(tally, muscle).map(causeView),
    };
  });
}

function dayView(
  week: WeekCheck,
  day: DayTally,
  settings: CheckSettings,
  { routineOf }: Known,
): WeekView['days'][number] {
  const { id, name, position } = day.day;
  const inARow = (muscle: string): CheckStatus =>
    worstWhere(
      week,
      (f) => f.kind === 'backToBack' && f.muscle === muscle && [f.dayId, f.otherDayId].includes(id),
    );
  return {
    ...{ day_id: id, routine_id: routineOf(id), name, position },
    sets: rounded(day.workSets),
    minutes: day.minutes,
    minutes_status:
      settings.sessionMinutes === null
        ? null
        : statusId(worstWhere(week, (f) => f.kind === 'sessionTime' && f.dayId === id)),
    muscles: [...day.muscleSets.keys()].map((muscle) => {
      const status = inARow(muscle);
      return {
        muscle,
        sets: rounded(setsOnDay(day, muscle)),
        in_a_row: status === 'onTarget' ? null : statusId(status),
      };
    }),
  };
}

function weekView(check: PlanCheck, index: number, week: WeekCheck, known: Known): WeekView {
  const { tally } = week;
  const volume = check.volumes[index];
  return {
    week_number: tally.week.weekNumber ?? 1,
    kind: tally.week.kind,
    sets: rounded(volume?.sets ?? 0),
    status: statusId(worstOf(week.findings.map((f) => f.status))),
    muscles: musclesView(week, check.settings),
    days: tally.days.map((day) => dayView(week, day, check.settings, known)),
    balances: BALANCES.map((balance) => {
      const sets = balanceSets(tally, balance);
      return {
        check: checkId(balance.kind),
        first: { side: balance.first, sets: rounded(sets.first) },
        second: { side: balance.second, sets: rounded(sets.second) },
        ...balance.guideline,
        status: statusId(worstWhere(week, (f) => f.kind === balance.kind)),
      };
    }),
    movements: patternSets(tally).map(({ pattern, sets }) => ({
      movement: patternId(pattern),
      name: PATTERN_NAMES[pattern],
      sets: rounded(sets),
    })),
    reps: repMixOf(slotsOfWeek(tally)),
    not_classified: unclassified(tally).map(({ exerciseId }) => ({
      exercise_id: exerciseId,
      name: known.nameOf(exerciseId),
    })),
  };
}

/** The names of what the check points at. */
function namesIn(view: Pick<PlanCheckView, 'findings' | 'weeks'>, { nameOf }: Known) {
  const causes = [
    ...view.findings.flatMap((found) => found.causes),
    ...view.weeks.flatMap((week) => week.muscles.flatMap((muscle) => muscle.causes)),
  ];
  const ids = [...new Set(causes.map((cause) => cause.exercise_id))];
  return Object.fromEntries(ids.map((id) => [id, nameOf(id)]));
}

export function planCheckView(
  check: PlanCheck,
  subject: PlanCheckView['subject'],
  { detail, ...known }: Known & { detail: 'full' | 'summary' },
): PlanCheckView {
  const words = wordsOf(check, known.nameOf);
  const isEmpty = isEmptyCheck(check);
  // The app says nothing of a plan with no exercise in it, so neither do its counts.
  const all = isEmpty ? [] : check.findings;
  const counts = countsOf(all);
  const { goal, level, sessionMinutes } = check.settings;
  const said = {
    findings: issuesOf(all).map((found) => findingView(found, words)),
    weeks:
      detail === 'summary'
        ? []
        : check.weeks.map((week, index) => weekView(check, index, week, known)),
  };
  return {
    subject,
    checked_for: { goal, level, session_minutes: sessionMinutes },
    is_empty: isEmpty,
    counts: {
      on_target: counts.onTarget,
      worth_a_look: counts.worthALook,
      holding_back: counts.holdingBack,
    },
    on_target: [...statusesOf(all)]
      .filter(([, status]) => status === 'onTarget')
      .map(([kind]) => ({ check: checkId(kind), name: CHECK_NAMES[kind] })),
    shown_week: check.typicalWeek + 1,
    ...said,
    exercise_names: namesIn(said, known),
  };
}
