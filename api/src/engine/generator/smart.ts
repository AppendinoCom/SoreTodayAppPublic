import type { LifterCalendar } from '../calendar/lifter-calendar.js';
import type { TrainingGoal } from '../cardio/prefs.js';
import type { GymHere } from '../loads/gym-loads.js';
import type { WeightGrid } from '../loads/weight-grid.js';
import { freshnessFrom, type MuscleRecovery } from '../stats/recovery.js';
import type { PlannerProfile } from '../week-planner/candidates.js';
import { setsFor, sparing, type AheadAdjustment } from './ahead.js';
import { appealOf, neverPicked, type Taste } from './appeal.js';
import { withSmartBands } from './bands.js';
import {
  planConditioning,
  type CardioCoach,
  type ConditioningBlock,
  type ConditioningRequest,
} from './conditioning.js';
import { infoOfLift, type LiftCatalogue, type LiftExercise } from './lift-exercise.js';
import { chooseLifts, isBigLift, type Pick } from './lifts.js';
import { suggestLoad, type LoadInput, type LoadSuggestion } from './load-advice.js';
import { exerciseUse, type PastWorkout } from './past.js';
import { MIN_SETS, prescriptionFor, type GoalPrescription, type Level } from './prescription.js';
import {
  lighterLifts,
  LIGHTER_BLOCK_MINUTES,
  workingSetsOf,
  type ReadinessAdjustment,
  type SmartReadiness,
} from './readiness.js';
import {
  targetSession,
  weeklySetsOf,
  type SessionChoice,
  type SessionTarget,
} from './session-target.js';
import {
  pairSupersets,
  smartSeconds,
  tidySupersets,
  withWorkingCount,
  workingCount,
  type Slot,
} from './slots.js';

/**
 * A session for one day (the app's `smart_generator.dart`). The muscles come from the choice, for
 * "auto" from the split, recovery and the week so far; the goal and the level decide reps, rest,
 * effort and sets; the lifter's marks and the gym decide the exercises. The session is trimmed
 * until it fits the time, and each exercise gets a weight from the lifter's own log. Nothing here
 * reads a clock: the same request gives the same workout.
 */
export interface SmartProfile {
  goal: TrainingGoal;
  split: PlannerProfile['split'];
  level: Level;
  /** Whether planned sets say how many reps to leave in reserve. */
  withRir: boolean;
}

export interface SmartRequest {
  exercises: LiftCatalogue;
  workouts: readonly PastWorkout[];
  now: Date;
  calendar: LifterCalendar;
  minutes: number;
  profile: SmartProfile;
  taste: Taste;
  choice: SessionChoice;
  /** Only exercises this gym is known to allow. */
  gym: GymHere | null;
  recovery: readonly MuscleRecovery[];
  seed: number;
  gridOf: (exercise: LiftExercise) => WeightGrid;
  barWeight: number;
  coach: Omit<CardioCoach, 'goal' | 'now'>;
  ahead: AheadAdjustment;
  readiness: ReadinessAdjustment;
}

export interface SmartLift {
  slot: Slot;
  exercise: LiftExercise;
  /** The muscle it was chosen for. */
  muscle: string;
  load: LoadSuggestion | null;
}

export interface SmartWorkout {
  target: SessionTarget;
  lifts: SmartLift[];
  prescription: GoalPrescription;
  withRir: boolean;
  /** The time the lifter asked for. */
  minutes: number;
  conditioning: ConditioningBlock | null;
  ahead: AheadAdjustment;
  readiness: SmartReadiness;
}

/** From this many minutes down, or for fat loss, the small lifts are done in supersets. */
const SUPERSET_MINUTES = 40;
/** Supersets save time, so such a session is planned longer and trimmed to what fits. */
const SUPERSET_STRETCH = 1.2;
/** A session is over the time when its estimate passes it by more than this. */
const SLACK_SECONDS = 60;
/** Lifts added for needs still open when the sets are in and time is left. */
const EXTRA_LIFTS = 2;
/** Roughly what a working set takes besides the rest, warm-ups and set-up included. */
const WORK_SECONDS = 60;
/** Working sets a lift keeps before the session drops a small lift. */
const KEPT_SETS = 3;
/** A session keeps this many lifts whatever the time, and more than so many may lose one. */
const FEWEST_LIFTS = 2;
const FEW_LIFTS = 3;

/** How many lifts a session starts from: as many as get three sets each at the big lifts' rest. */
export function liftCount(
  minutes: number,
  { compound }: GoalPrescription,
  withSupersets: boolean,
): number {
  const perSet = (withSupersets ? compound.rest / 2 : compound.rest) + WORK_SECONDS;
  const fits = Math.floor((minutes * 60) / (KEPT_SETS * perSet));
  const most = Math.max(FEWEST_LIFTS, Math.round(minutes / 10));
  return Math.min(most, Math.max(FEWEST_LIFTS, fits));
}

interface Planned {
  slot: Slot;
  pick: Pick;
  /** Its working sets as they were chosen, before the plans ahead and the trimming. */
  raw: number;
}

/** The lift to take a set off: the one with the most over `floor`, small lifts first. */
function toTrim(lifts: readonly Planned[], floor: number): number | null {
  for (const isBig of [false, true]) {
    let trim: number | null = null;
    lifts.forEach(({ slot, pick }, index) => {
      const count = workingCount(slot);
      if (isBigLift(pick) !== isBig || count <= floor) return;
      if (trim === null || count > workingCount(lifts[trim]!.slot)) trim = index;
    });
    if (trim !== null) return trim;
  }
  return null;
}

function withoutLift(lifts: readonly Planned[], index: number): Planned[] {
  const left = lifts.filter((_, at) => at !== index);
  const slots = tidySupersets(left.map(({ slot }) => slot));
  return left.map((lift, at) => ({ ...lift, slot: slots[at]! }));
}

/** One step shorter: a set off, else a lift dropped; null when nothing more can go. */
function shorter(lifts: readonly Planned[]): Planned[] | null {
  const trimmed = (floor: number): Planned[] | null => {
    const index = toTrim(lifts, floor);
    if (index === null) return null;
    return lifts.map((lift, at) =>
      at === index
        ? { ...lift, slot: withWorkingCount(lift.slot, workingCount(lift.slot) - 1) }
        : lift,
    );
  };
  const small = lifts.findLastIndex(({ pick }) => !isBigLift(pick));
  const dropped = () => withoutLift(lifts, small >= 0 ? small : lifts.length - 1);
  const bySets = trimmed(KEPT_SETS);
  if (bySets !== null) return bySets;
  if (lifts.length > FEW_LIFTS) return dropped();
  return trimmed(MIN_SETS) ?? (lifts.length > FEWEST_LIFTS ? dropped() : null);
}

/** Fewer lifts done properly rather than many with token sets. */
function fitted(lifts: readonly Planned[], budget: number): Planned[] {
  let fits = [...lifts];
  while (smartSeconds(fits.map(({ slot }) => slot)) > budget + SLACK_SECONDS) {
    const next = shorter(fits);
    if (next === null) break;
    fits = next;
  }
  return fits;
}

interface Frame {
  prescription: GoalPrescription;
  target: SessionTarget;
  conditioning: ConditioningBlock | null;
  /** How fresh the choice takes the muscles to be, the plans ahead counted. */
  recovery: readonly MuscleRecovery[];
}

/** The lifts chosen, set for the plans ahead, paired and trimmed to the time. */
function plannedLifts(request: SmartRequest, frame: Frame): Planned[] {
  const { minutes, profile, ahead, exercises, workouts } = request;
  const { prescription, target, conditioning, recovery } = frame;
  const withSupersets = minutes <= SUPERSET_MINUTES || profile.goal === 'loseFat';
  const count = liftCount(minutes - (conditioning?.minutes ?? 0), prescription, withSupersets);
  const use = exerciseUse(workouts);
  const reservedSeconds = (conditioning?.minutes ?? 0) * 60;
  const chosen = chooseLifts({
    ...{ use, prescription, reservedSeconds, needs: target.needs, seed: request.seed },
    ...{ gym: request.gym, exercises: exercises.values(), withRir: profile.withRir },
    minutes: withSupersets ? Math.round(minutes * SUPERSET_STRETCH) : minutes,
    freshnessOf: freshnessFrom(recovery),
    appeal: appealOf(request.taste, use, request.now.getTime()),
    excluded: neverPicked(request.taste),
    ...{ exerciseCount: count, maxExercises: count + EXTRA_LIFTS },
  });
  const slots = chosen.slots.map((slot, index) => {
    const working = workingCount(slot);
    const { muscle } = chosen.picks[index]!;
    const sets = setsFor(ahead, muscle, working, {
      ...{ isLeading: index < 2, max: prescription.maxSets },
    });
    return sets === working || working === 0 ? slot : withWorkingCount(slot, sets);
  });
  const paired = withSupersets
    ? pairSupersets(slots, exercises, profile.goal !== 'getStronger')
    : slots;
  const lifts = paired.map((slot, index) => ({
    ...{ slot, pick: chosen.picks[index]!, raw: workingCount(chosen.slots[index]!) },
  }));
  return fitted(lifts, minutes * 60 - reservedSeconds);
}

/** The finished lifts and the block as the day's Readiness asks; hold changes only the weights. */
function eased(
  request: SmartRequest,
  frame: Frame,
  lifts: readonly Planned[],
  asked: ConditioningRequest,
): { slots: Slot[]; conditioning: ConditioningBlock | null; readiness: SmartReadiness } {
  const { readiness: adjustment, ahead } = request;
  const { conditioning, prescription } = frame;
  const slots = lifts.map(({ slot }) => slot);
  const nothing = { uncut: new Map(), patched: [], blockBefore: null };
  if (adjustment.level !== 'lighter')
    return { slots, conditioning, readiness: { adjustment, ...nothing } };
  const { maxSets: max } = prescription;
  const lighter = lighterLifts(
    lifts.map(({ slot, pick, raw }) => ({
      ...{ slot, raw, isSmall: !isBigLift(pick) },
      // Not leading: a lighter day is never harder for a rest day tomorrow.
      aheadOnly: setsFor(ahead, pick.muscle, raw, { isLeading: false, max }),
    })),
    adjustment,
  );
  if (conditioning === null || conditioning.placement === 'warmUp')
    return { ...lighter, conditioning };
  const easy = planConditioning(coachOf(request), {
    ...{ ...asked, easyMaxMinutes: LIGHTER_BLOCK_MINUTES },
  });
  return {
    slots: lighter.slots,
    conditioning: easy ?? conditioning,
    readiness: { ...lighter.readiness, blockBefore: conditioning },
  };
}

export const coachOf = ({ coach, profile, now }: SmartRequest): CardioCoach => ({
  ...{ ...coach, goal: profile.goal, now },
});

export const loadInputOf = (request: SmartRequest): LoadInput => ({
  ...{ workouts: request.workouts, exercises: request.exercises, now: request.now.getTime() },
  ...{ level: request.profile.level, gridOf: request.gridOf, barWeight: request.barWeight },
});

function frameOf(request: SmartRequest): Frame & { asked: ConditioningRequest } {
  const { profile, ahead, exercises, workouts, now, minutes } = request;
  const prescription = prescriptionFor(profile.goal, profile.level);
  const recovery = sparing(ahead, request.recovery);
  const infoOf = (id: string) => {
    const exercise = exercises.get(id);
    return exercise === undefined ? undefined : infoOfLift(exercise);
  };
  const weeklySets = weeklySetsOf(workouts, infoOf, now, request.calendar);
  const target = targetSession(
    request.choice,
    { split: profile.split, recovery, weeklySets, weeklyTarget: prescription.weeklySets },
    request.recovery,
  );
  const asked: ConditioningRequest = {
    ...{ choice: ahead.cardio ?? 'auto', sessionMinutes: minutes, focus: target.focus },
    freshnessOf: freshnessFrom(recovery),
  };
  const conditioning = planConditioning(coachOf(request), asked);
  return { prescription, recovery, target, asked, conditioning };
}

export function smartWorkout(request: SmartRequest): SmartWorkout {
  const { asked, ...frame } = frameOf(request);
  const planned = plannedLifts(request, frame);
  const banded = withSmartBands(
    planned.map(({ slot, pick }) => ({ slot, exercise: pick.exercise })),
    { catalogue: request.exercises, workouts: request.workouts, gym: request.gym },
  );
  const lifts = planned.map((lift, index) => ({ ...lift, slot: banded[index]!.slot }));
  const { slots, conditioning, readiness } = eased(request, frame, lifts, asked);
  const input = loadInputOf(request);
  const { prescription, target } = frame;
  return {
    ...{ target, prescription, conditioning, readiness, ahead: request.ahead },
    ...{ withRir: request.profile.withRir, minutes: request.minutes },
    lifts: slots.map((slot, index) => {
      const { exercise } = banded[index]!;
      const wish = { rule: prescription.rule, ease: readiness.adjustment.level };
      return {
        ...{ slot, exercise, muscle: lifts[index]!.pick.muscle },
        // A band picked per set is no weight to suggest.
        load:
          slot['input'] === 'choice'
            ? null
            : suggestLoad(input, exercise, { ...wish, working: workingSetsOf(slot) }),
      };
    }),
  };
}
