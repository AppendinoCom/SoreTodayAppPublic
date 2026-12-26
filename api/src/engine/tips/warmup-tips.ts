import type { WeightGrid } from '../loads/weight-grid.js';
import type { EarlierSession } from '../workout/previous-values.js';
import type { DoneSet } from '../workout/sheet-types.js';
import { isEasy, type ExerciseHistory } from './exercise-history.js';
import type { SetTip } from './tip.js';
import { deloadShare, doneToday, tipFor, type TipContext } from './tip-context.js';

/** The warm-ups of a slot (the app's `warmup_tips.dart` and `warmup_history.dart`). */

/** A warm-up more than this far from its tip is the lifter's own choice: the next ones follow it. */
const TOLERANCE = 0.1;

interface Ramp {
  share: number;
  reps: readonly [number, number];
}
const step = (share: number, from: number, to: number): Ramp => ({ share, reps: [from, to] });

/** The shares of the working weight for one, two, three and four or more warm-ups. */
const RAMPS: readonly (readonly Ramp[])[] = [
  [step(0.6, 6, 10)],
  [step(0.5, 6, 10), step(0.7, 4, 6)],
  [step(0.45, 6, 10), step(0.65, 4, 6), step(0.85, 3, 4)],
  [step(0.45, 6, 10), step(0.6, 4, 6), step(0.75, 3, 5), step(0.85, 2, 4)],
];

/** The warm-up at `index` of `count`; a fifth and later one repeats the fourth. */
function rampOf(count: number, index: number): Ramp {
  const ramp = RAMPS[Math.min(Math.max(count, 1), RAMPS.length) - 1]!;
  return ramp[Math.min(index, ramp.length - 1)]!;
}

/** A warm-up the lifter did before at one position, and the working weight of that day. */
interface PastWarmup {
  weight: number;
  reps: number;
  working: number | null;
}

type Weighed = DoneSet & { weight: number; reps: number };
const isWeighed = (set: DoneSet): set is Weighed => (set.weight ?? 0) > 0 && (set.reps ?? 0) > 0;

/** The weight of the first working set of a session that has one. */
const firstWorkingWeight = ({ sets }: EarlierSession): number | null =>
  sets
    .filter((set) => set.type === 'working' && (set.weight ?? 0) > 0)
    .toSorted((a, b) => a.index - b.index)[0]?.weight ?? null;

function latestWarmup(sessions: readonly EarlierSession[], index: number): PastWarmup | null {
  let latest: { at: number; past: PastWarmup } | null = null;
  for (const session of sessions) {
    const at = Date.parse(session.at);
    if (latest !== null && at <= latest.at) continue;
    const set = session.sets
      .filter((each) => each.type === 'warmup' && each.index === index)
      .find(isWeighed);
    if (set === undefined) continue;
    const { weight, reps } = set;
    latest = { at, past: { weight, reps, working: firstWorkingWeight(session) } };
  }
  return latest?.past ?? null;
}

/** The latest warm-up at a position: from a normal week while there is one, else from any. */
const pastWarmup = ({ sessions }: ExerciseHistory, index: number): PastWarmup | null =>
  latestWarmup(
    sessions.filter((session) => !isEasy(session)),
    index,
  ) ?? latestWarmup(sessions, index);

/** What a warm-up is expected to be today, before today's warm-ups move it. */
interface Expected {
  weight: number;
  repsMin: number;
  repsMax: number;
  past: PastWarmup | null;
  factor: number;
}

/**
 * A warm-up done before, moved with the working weight. The weight the lifter chose stays while the
 * change is under half a step, unless it is off the step they picked for suggestions.
 */
function fromPast(past: PastWarmup, working: number, grid: WeightGrid): Expected {
  const ratio = past.working === null || past.working <= 0 ? 1 : working / past.working;
  const scaled = past.weight * ratio;
  const keeps = Math.abs(scaled - past.weight) < grid.step / 2 && grid.keeps(past.weight);
  return {
    weight: keeps ? past.weight : grid.nearest(scaled),
    ...{ repsMin: past.reps, repsMax: past.reps, past, factor: ratio },
  };
}

/** Shares of `share`, or the lifter's own earlier warm-ups moved to a first working set of `past`. */
function expectedWarmups(context: TipContext, share: number, past: number): Expected[] {
  const { warmups, history, grid } = context;
  return warmups.map((_, index) => {
    const done = pastWarmup(history, index);
    if (done !== null) return fromPast(done, past, grid);
    const ramp = rampOf(warmups.length, index);
    const [repsMin, repsMax] = ramp.reps;
    const weight = grid.nearest(share * ramp.share);
    return { weight, repsMin, repsMax, past: null, factor: ramp.share };
  });
}

/** Exactly 10 % off still counts as following the tip. */
const offRatio = (ratio: number): number | null =>
  Math.abs(ratio - 1) <= TOLERANCE + 1e-9 ? null : ratio;

/** The last warm-up logged today before `index` as a share of what was expected of it. */
function ratioBefore(
  context: TipContext,
  index: number,
  expected: readonly Expected[],
): number | null {
  for (let at = index - 1; at >= 0; at -= 1) {
    const done = doneToday(context, 'warmup', at);
    if (done === null) continue;
    const weight = expected[at]?.weight ?? 0;
    return weight <= 0 ? null : offRatio(done.weight / weight);
  }
  return null;
}

/**
 * The tips of the warm-ups, lighter in a deload: as the lifter did them before, moved to `working`
 * (the tip of today's first working set), or a share of the expected working weight; rescaled once
 * a warm-up of today was logged more than 10 % off its tip.
 */
export function warmupTips(context: TipContext, working: number | null): (SetTip | null)[] {
  const { warmups, projected, grid } = context;
  if (projected === null) return warmups.map(() => null);
  // A percentage is lighter in a deload by itself.
  const share = context.planned === null ? projected * deloadShare(context.maxRir) : projected;
  const expected = expectedWarmups(context, share, working ?? share);
  return warmups.map((set, index) => {
    const planned = expected[index]!;
    const ratio = ratioBefore(context, index, expected);
    const { past, repsMin, repsMax, factor } = planned;
    const says = { repsMin, repsMax, factor, baseReps: past?.reps ?? null };
    return ratio === null
      ? tipFor(set, index, past === null ? 'warmup' : 'warmupHistory', {
          ...says,
          ...{ weight: planned.weight, baseWeight: past?.weight ?? null },
        })
      : tipFor(set, index, 'warmupAdjusted', {
          ...says,
          ...{ weight: grid.nearest(planned.weight * ratio), baseWeight: planned.weight },
        });
  });
}

/**
 * How today's warm-ups went against what was expected of them; null when none is logged, or the
 * lifter stayed within 10 % of it, so rounding never counts as "stronger today".
 */
export function warmupRatio(context: TipContext, working: number | null): number | null {
  const { projected, warmups } = context;
  if (projected === null) return null;
  const expected = expectedWarmups(context, projected, working ?? projected);
  return ratioBefore(context, warmups.length, expected);
}
