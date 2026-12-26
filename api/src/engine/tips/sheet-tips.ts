import { weightStepsFor, type GymHere, type LoadedExercise } from '../loads/gym-loads.js';
import { loadingOf } from '../loads/plate-loading.js';
import { WeightGrid } from '../loads/weight-grid.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import type { JsonRecord } from '../plan/program-day.js';
import { repRangeOf } from '../plan/rep-target.js';
import { ruleOfSlot } from '../progression/progression-rule.js';
import { isIncrease, isReset } from '../progression/rule-step.js';
import { detectBarKind, isBodyweight } from '../workout/exercise-load.js';
import type { EarlierSession } from '../workout/previous-values.js';
import { isClosed, isWarmup, type SheetExercise, type SheetLine } from '../workout/sheet-types.js';
import { isWorking, rirOf, type WeekEffort } from './deload-week.js';
import { exerciseHistoryOf } from './exercise-history.js';
import { NO_TIPS, type ReadinessEase, type SetTip, type SlotTips } from './tip.js';
import type { TipSettings } from './tip-settings.js';
import { isCompoundSlot, suggestSets } from './weight-tips.js';

/** What the tips of an exercise of a workout are counted from, besides its sheet. */
export interface SheetTipsInput {
  exercise: LoadedExercise | null;
  /** How the exercise is logged at this gym (`numeric`, `time`, `choice`…). */
  inputMode: string;
  settings: TipSettings;
  /** The gym trained at; null without one. */
  gym: GymHere | null;
  /** The exercise in the workouts started before this one. */
  sessions: readonly EarlierSession[];
  /** When the lifter last took a new reference for its progress. */
  resetAt: string | null;
  /** The last set of any exercise before this workout. */
  lastTrainedAt: string | null;
  now: number;
  week: WeekEffort;
  /** The progression rule of the workout's routine or program day. */
  routineRule: unknown;
  ease: ReadinessEase;
  /** The one-rep max its planned percentages count from; null while it is not known. */
  max: number | null;
  /** With effort hidden no set aims for a RIR; a lighter week still reads as a deload by the plan. */
  tracksEffort: boolean;
}

/** The weights the tips of an exercise are rounded to: the gym's, the lifter's plates, their step. */
export function gridOf(
  input: Pick<SheetTipsInput, 'exercise' | 'inputMode' | 'settings' | 'gym'>,
): WeightGrid {
  const { exercise, settings, gym } = input;
  const { unit, step: choice, plates } = settings;
  if (exercise === null || input.inputMode !== 'numeric') return new WeightGrid({ unit, choice });
  const bar = settings.showsPlates ? detectBarKind(exercise.name, exercise.equipment) : null;
  return new WeightGrid({
    ...{ unit, choice },
    loading: bar === null ? null : loadingOf(bar, plates),
    steps: gym === null ? null : weightStepsFor(exercise, gym, plates),
  });
}

/**
 * The weight tips of an exercise in a workout that is being done (the app's `sheetTips`): from its
 * plan, what is logged of it so far, the lifter's past and the program week. None for an exercise
 * outside the plan, where nothing says what its sets aim for, and for one passed on or completed.
 */
export function sheetTips(sheet: SheetExercise, input: SheetTipsInput): SlotTips {
  const { settings, week, tracksEffort, exercise } = input;
  if (sheet.slot === null || isClosed(sheet) || !settings.showsTips) return NO_TIPS;
  const slot: JsonRecord = { ...sheet.slot, input: input.inputMode };
  const plan = plannedSetsOf(slot);
  const rule = ruleOfSlot(slot, input.routineRule);
  if (input.inputMode !== 'numeric' && rule !== 'time') return NO_TIPS;
  const storedRirs = plan.filter(isWorking).map(rirOf);
  const lastTrainedAt = input.lastTrainedAt === null ? null : Date.parse(input.lastTrainedAt);
  return suggestSets({
    plan: tracksEffort ? plan : plan.map((set) => ({ ...set, rir: null })),
    logged: sheet.lines.flatMap((line) => line.logged ?? []),
    history: exerciseHistoryOf(input.sessions, sheet.slotId, input.resetAt),
    grid: gridOf(input),
    ...{ now: input.now, lastTrainedAt, ease: input.ease, max: input.max, rule },
    isCompound: isCompoundSlot(slot),
    isBodyweight: isBodyweight(exercise?.equipment ?? []),
    week: tracksEffort || week.isOutside ? week : { ...week, storedRirs },
  });
}

/**
 * The tip of a set among `tips` (the app's `tipOfLine`); none for a set on top of the plan. A
 * warm-up whose plan names its reps keeps them over the generic reps of a share, but not over the
 * reps the lifter did in their own warm-up before.
 */
export function tipOfLine(tips: SlotTips, line: SheetLine): SetTip | null {
  if (line.extra) return null;
  const tip = tips.sets.find((each) => each?.type === line.type && each.index === line.index);
  if (tip === undefined || tip === null) return null;
  const planned = line.planned?.['reps'];
  if (!isWarmup(line) || typeof planned !== 'string' || tip.baseReps !== null) return tip;
  const range = repRangeOf(planned);
  return { ...tip, repsMin: range?.min ?? null, repsMax: range?.max ?? null };
}

/**
 * The set to do next (the app's `nextLine`): the first open one after the last set logged; warm-ups
 * left open behind it are over. Null when nothing is left and for a closed exercise.
 */
export function nextLine<L extends SheetLine>(sheet: {
  skipped: boolean;
  completedAt: string | null;
  lines: readonly L[];
}): L | null {
  if (sheet.skipped || sheet.completedAt !== null) return null;
  const { lines } = sheet;
  const lastLogged = lines.findLastIndex((line) => line.logged !== null);
  return (
    lines.slice(lastLogged + 1).find((line) => line.logged === null) ??
    lines.find((line) => line.logged === null && !isWarmup(line)) ??
    null
  );
}

/**
 * The RIR a tip may name on a set (the app's `tipRir`): none on a warm-up, none where the plan
 * names it already, none where the exercise aims for no RIR at all or its effort is hidden.
 */
export function tipRir(
  sheet: SheetExercise,
  line: SheetLine,
  tip: SetTip,
  tracksEffort: boolean,
): number | null {
  if (!tracksEffort || isWarmup(line) || sheet.slot === null) return null;
  const asks = plannedSetsOf(sheet.slot).some(
    (set) => set.type !== 'warmup' && rirOf(set) !== null,
  );
  return asks && rirOf(line.planned ?? undefined) === null ? tip.rir : null;
}

export const TIP_TRENDS = ['up', 'down', 'steady'] as const;
export type TipTrend = (typeof TIP_TRENDS)[number];

/** Which way a tip moves a working set against what it starts from (the app's `tipTrend`). */
export function tipTrend({ type, reason, rule, weight, baseWeight }: SetTip): TipTrend {
  if (type !== 'working') return 'steady';
  if (rule !== null && reason === 'rule')
    return isIncrease(rule.outcome) ? 'up' : isReset(rule.outcome) ? 'down' : 'steady';
  const change = weight === null || baseWeight === null ? 0 : weight - baseWeight;
  if (Math.abs(change) < 0.01) return 'steady';
  return change > 0 ? 'up' : 'down';
}
