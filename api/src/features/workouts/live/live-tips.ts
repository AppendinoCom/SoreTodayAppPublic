import type { UserTransaction } from '../../../db/user-scope.js';
import { choiceTipOf } from '../../../engine/bands/choice-progress.js';
import type { ChoiceScale } from '../../../engine/bands/choice-scale.js';
import type { GymHere, LoadedExercise } from '../../../engine/loads/gym-loads.js';
import type { JsonRecord } from '../../../engine/plan/program-day.js';
import type { RuleStep } from '../../../engine/progression/rule-step.js';
import { NO_WEEK, weekEffortOf } from '../../../engine/tips/deload-week.js';
import { sheetTips, tipOfLine, tipRir, tipTrend } from '../../../engine/tips/sheet-tips.js';
import type { TipSettings } from '../../../engine/tips/tip-settings.js';
import { NO_TIPS, type SetTip, type SlotTips } from '../../../engine/tips/tip.js';
import { hasTarget, tipValues } from '../../../engine/tips/tip-values.js';
import { previousValueOf } from '../../../engine/workout/previous-values.js';
import type { DoneSet, SheetExercise, SheetLine } from '../../../engine/workout/sheet-types.js';
import type { DecodedRow } from '../../../model/decode.js';
import type { Past } from './live-past.js';
import type { LiveWorkoutRepository } from './live.repository.js';
import type { LiveExercise, LiveTip } from './live.schemas.js';

/** What to put on the bar and why, for each set of a workout that is being done. */

export interface TipsDeps {
  live: Pick<LiveWorkoutRepository, 'lastTrainedAt'>;
  now(): Date;
}

/** What a workout's suggestions go by, besides its sheet. */
interface TipsOf {
  workout: DecodedRow<'workouts'>;
  plan: {
    effort: 'on' | 'off' | null;
    /** The progression rule of the routine or the day; a slot's own wins over it. */
    progression: unknown;
    /** The program as written, for what its week is for; null outside a program. */
    program: JsonRecord | null;
  };
  gym: GymHere | null;
  settings: TipSettings;
}

/** An exercise of the sheet with what its suggestions are counted from. */
interface Suggested {
  sheet: SheetExercise;
  exercise: LoadedExercise | null;
  inputMode: string;
  /** The list its load is picked from; null where the load is typed. */
  scale: ChoiceScale | null;
  past: Past;
  /** The one-rep max its planned percentages count from; null without one. */
  max: number | null;
}

/** The suggestions of one exercise. */
export interface ExerciseTips {
  about: Pick<LiveExercise, 'easy_week' | 'effort_limit' | 'break_days' | 'progression'>;
  of(line: SheetLine): LiveTip | null;
}

const stepView = (step: RuleStep): NonNullable<LiveExercise['progression']> => ({
  ...{ rule: step.rule, outcome: step.outcome },
  ...{ weight: step.weight, base_weight: step.baseWeight, reps: step.repsMin },
  ...{ seconds: step.seconds, base_seconds: step.baseSeconds, reached: step.reached },
  ...{ misses: step.misses, miss_limit: step.missLimit },
});

const aboutOf = (tips: SlotTips): ExerciseTips['about'] => {
  const step = tips.sets.find((tip) => tip !== null && tip.rule !== null)?.rule ?? null;
  return {
    ...{ easy_week: tips.easyWeek, effort_limit: tips.deloadRir, break_days: tips.breakDays },
    progression: step === null ? null : stepView(step),
  };
};

const holdOf = (line: SheetLine): number | null => {
  const seconds = line.planned?.['holdSeconds'];
  return typeof seconds === 'number' ? Math.round(seconds) : null;
};

function weightTip(tip: SetTip, rir: number | null, line: SheetLine, earlier: DoneSet | null) {
  const { weight, weightText, reps, seconds } = tipValues(tip, earlier, holdOf(line));
  return {
    ...{ reason: tip.reason, trend: tipTrend(tip), weight: tip.weight, weight_text: null },
    ...{ reps_min: tip.repsMin, reps_max: tip.repsMax, or_more: tip.orMore },
    ...{ seconds: tip.seconds, rir, factor: tip.factor },
    ...{ base_weight: tip.baseWeight, base_weight_text: null, base_reps: tip.baseReps },
    ...{ percent: tip.percent, one_rep_max: tip.oneRepMax },
    values: { weight, weight_text: weightText, reps, seconds, meters: null, rir: null },
  } satisfies LiveTip;
}

/** The next harder value of a list, once last time's set reached the top of its range. */
function listTip(scale: ChoiceScale, line: SheetLine, last: readonly DoneSet[]): LiveTip | null {
  const previous = last.find((set) => set.type === line.type && set.index === line.index) ?? null;
  const tip = choiceTipOf(scale, line.planned, previous);
  if (tip === null) return null;
  const { value, from, reps } = tip;
  return {
    ...{ reason: 'harderChoice', trend: 'up', weight: null, weight_text: value },
    ...{ reps_min: null, reps_max: null, or_more: false, seconds: null, rir: null, factor: null },
    ...{ base_weight: null, base_weight_text: from, base_reps: reps },
    ...{ percent: null, one_rep_max: null },
    values: { weight: null, weight_text: value, reps, seconds: null, meters: null, rir: null },
  };
}

/**
 * Suggestions for the exercises of a workout, by the app's rules (`engine/tips`). A finished
 * workout gets none: nothing in it is still to be done.
 */
export async function workoutTipsOf(
  deps: TipsDeps,
  trx: UserTransaction,
  { workout, plan, gym, settings }: TipsOf,
): Promise<(of: Suggested) => ExerciseTips> {
  const { started_at, completed_at, week_number, day_id, readiness } = workout.data;
  if (completed_at !== null) return () => ({ about: aboutOf(NO_TIPS), of: () => null });
  const before = { startedAt: started_at, workoutId: workout.id };
  const lastTrainedAt = await deps.live.lastTrainedAt(trx, before);
  const tracksEffort = plan.effort === null ? settings.tracksEffort : plan.effort === 'on';
  const weekOf = ({ slotId, slot }: SheetExercise) =>
    plan.program === null || slot === null || week_number === null || day_id === null
      ? NO_WEEK
      : weekEffortOf(plan.program, {
          ...{ weekNumber: week_number, dayId: day_id, slotId: slotId ?? '' },
        });
  return ({ sheet, exercise, inputMode, scale, past, max }) => {
    const tips = sheetTips(sheet, {
      ...{ exercise, inputMode, settings, gym, tracksEffort, lastTrainedAt, max },
      ...{ sessions: past.all, resetAt: past.resetAt, now: deps.now().getTime() },
      ...{ week: weekOf(sheet), routineRule: plan.progression, ease: readiness?.level ?? 'none' },
    });
    return {
      about: aboutOf(tips),
      of(line) {
        if (scale !== null) return listTip(scale, line, past.last);
        const tip = tipOfLine(tips, line);
        if (tip === null || !hasTarget(tip)) return null;
        const earlier = previousValueOf(past.counted, line, { byText: false });
        return weightTip(tip, tipRir(sheet, line, tip, tracksEffort), line, earlier);
      },
    };
  };
}
