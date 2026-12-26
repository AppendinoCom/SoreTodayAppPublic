import { projectedWeight } from '../loads/epley.js';
import { percentOf } from '../loads/percent-target.js';
import type { WeightGrid } from '../loads/weight-grid.js';
import type { PlannedSet } from '../plan/planned-sets.js';
import { repRangeOf } from '../plan/rep-target.js';
import { DELOAD_RIR } from '../workout/previous-values.js';
import type { DoneSet } from '../workout/sheet-types.js';
import {
  highest,
  highestWorkingRir,
  isDeloadWeek,
  isWorking,
  rirOf,
  type WeekEffort,
} from './deload-week.js';
import { bestSet, breakDaysSince, type ExerciseHistory } from './exercise-history.js';
import type { ReadinessEase, SetTip, SlotTips, TipReason } from './tip.js';

/** What the tips of a slot are counted from. */
export interface TipsInput {
  /** The planned sets of the slot, in plan order. */
  plan: readonly PlannedSet[];
  /** The sets of the slot logged in the current workout. */
  logged: readonly DoneSet[];
  history: ExerciseHistory;
  grid: WeightGrid;
  /** The moment the tips are asked for. */
  now: number;
  /** The last set of any exercise before this workout. */
  lastTrainedAt: number | null;
  isCompound: boolean;
  week: WeekEffort;
  ease: ReadinessEase;
  /** The one-rep max the planned percentages count from; null while it is not known. */
  max: number | null;
}

/** The facts every rule of a slot's tips works from (the app's `TipContext`). */
export interface TipContext extends TipsInput {
  warmups: readonly PlannedSet[];
  working: readonly PlannedSet[];
  /** The highest target RIR of the working sets, 0 when none has one. */
  maxRir: number;
  isDeload: boolean;
  isIntro: boolean;
  easyWeek: SlotTips['easyWeek'];
  /** Days since the last training when it is a break; an easy week is never treated as one. */
  breakDays: number | null;
  /** Kept or made lighter for Readiness, unless the week is an easy one. */
  eased: boolean;
  /** The weight the plan itself gives the first working set, as a percentage. */
  planned: number | null;
  /** The weight the first working set is expected to go at today: the warm-ups count from it. */
  projected: number | null;
}

/** What a set asks for by its percentage, the lower end of a range; null without either. */
export function percentWeight(
  { max, grid }: Pick<TipsInput, 'max' | 'grid'>,
  set: PlannedSet | undefined,
): number | null {
  const target = percentOf(set?.['percent']);
  return target === null || max === null ? null : grid.atMost((max * target.min) / 100);
}

type Facts = Omit<TipContext, 'projected'>;

/**
 * The best earlier weight of the first working set that has one, or, when the top of its range was
 * reached with it, the heavier weight Epley gives for that top. No projection in an easy week,
 * after a break or on a Readiness day.
 */
function projectionOf(facts: Facts): number | null {
  const { working, history, grid } = facts;
  for (const [index, set] of working.entries()) {
    const best = bestSet(history, index);
    if (best === null || best.weight === null) continue;
    const top = repRangeOf(set['reps'])?.max ?? null;
    const isHeld = facts.easyWeek !== null || facts.breakDays !== null || facts.eased;
    if (isHeld || best.reps === null || top === null || best.reps < top) return best.weight;
    const projected = projectedWeight(best.weight, best.reps, top);
    return projected > best.weight ? grid.nearest(projected) : best.weight;
  }
  return null;
}

/** The facts of a slot; `ruleWeight` is what its progression rule asks for, for the warm-ups. */
export function tipContext(input: TipsInput, ruleWeight: number | null = null): TipContext {
  const { plan, week, history } = input;
  const working = plan.filter(isWorking);
  const maxRir = highestWorkingRir(working) ?? highest(week.storedRirs) ?? 0;
  const isDeload = isDeloadWeek(maxRir, week);
  const isIntro = !isDeload && week.kind === 'intro';
  const easyWeek = isDeload ? 'deload' : isIntro ? 'intro' : null;
  const lastTrainedAt = input.lastTrainedAt ?? history.lastTrainedAt;
  const facts: Facts = {
    ...input,
    warmups: plan.filter((set) => set.type === 'warmup'),
    ...{ working, maxRir, isDeload, isIntro, easyWeek },
    breakDays: easyWeek === null ? breakDaysSince(lastTrainedAt, input.now) : null,
    eased: input.ease !== 'none' && easyWeek === null,
    planned: percentWeight(input, working[0]),
  };
  const byRule = easyWeek === null ? ruleWeight : null;
  return { ...facts, projected: byRule ?? facts.planned ?? projectionOf(facts) };
}

/** The target RIR of a working set: its own, or with effort hidden the one the plan stores. */
export const targetRirOf = ({ working, week }: TipContext, index: number): number | null =>
  rirOf(working[index]) ?? week.storedRirs[index] ?? null;

/** The set of the current workout, when it was logged with a weight. */
export const doneToday = (
  { logged }: TipContext,
  type: string,
  index: number,
): (DoneSet & { weight: number }) | null =>
  logged.find(
    (set): set is DoneSet & { weight: number } =>
      set.type === type && set.index === index && (set.weight ?? 0) > 0,
  ) ?? null;

/** A tip for a planned set, with its rep range and target RIR unless `says` names others. */
export function tipFor(
  set: PlannedSet,
  index: number,
  reason: TipReason,
  says: Partial<Omit<SetTip, 'type' | 'index' | 'reason'>> = {},
): SetTip {
  const range = repRangeOf(set['reps']);
  return {
    ...{ type: set.type, index, reason },
    ...{ weight: null, baseWeight: null, baseReps: null, repsOff: null, factor: null },
    ...{ seconds: null, orMore: false, rule: null, percent: null, oneRepMax: null },
    ...says,
    repsMin: says.repsMin ?? range?.min ?? null,
    repsMax: says.repsMax ?? range?.max ?? null,
    rir: says.rir ?? rirOf(set),
  };
}

/** The share of the usual weight at a target RIR: 80 % at 3, 70 % at 4, 60 % from 5, else all. */
export const deloadShare = (rir: number | null): number =>
  rir === null || rir < DELOAD_RIR ? 1 : Math.max(0.6, 1 - (rir - 1) * 0.1);

/** The share in a week marked a deload: as for RIR 3 at least, whatever its plan aims for. */
export const markedDeloadShare = (rir: number | null): number =>
  deloadShare(Math.max(rir ?? DELOAD_RIR, DELOAD_RIR));
