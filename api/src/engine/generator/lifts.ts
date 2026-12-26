import { hasKettlebellsFor } from '../gyms/kettlebell-pairs.js';
import { gymFitOf } from '../library/equipment-needs.js';
import {
  equipmentClassOf,
  isCompoundFamily,
  isStrengthExercise,
  movementOf,
} from '../library/movement.js';
import { browsable, stapleScore } from '../library/substitutes.js';
import type { GymHere } from '../loads/gym-loads.js';
import { gymItemsOf } from '../library/gym-items.js';
import { estimateSlotSeconds } from '../plan/day-estimate.js';
import { muscleMatches, muscleRegionOf } from '../stats/muscles.js';
import type { FreshnessOf } from '../stats/recovery.js';
import { DartRandom } from './dart-random.js';
import { freshestOf, isCompoundNeed, type FocusNeed } from './focus.js';
import type { LiftExercise } from './lift-exercise.js';
import type { ExerciseUse } from './past.js';
import { MIN_SETS, type GoalPrescription } from './prescription.js';
import { newSlot, type Slot } from './slots.js';

/**
 * Choosing the lifts of a workout (the app's `workout_generator.dart`): the needs are wanted
 * muscles and movements in order of importance; for each an exercise the gym allows is chosen, a
 * staple the lifter knows rather than an oddity, with the seed deciding among good ones. Exercises
 * are added, then sets, for as long as they fit the time.
 */
export interface LiftsRequest {
  exercises: Iterable<LiftExercise>;
  needs: readonly FocusNeed[];
  minutes: number;
  /** Only exercises this gym is known to allow; null rules nothing out. */
  gym: GymHere | null;
  freshnessOf: FreshnessOf;
  use: ReadonlyMap<string, ExerciseUse>;
  appeal: (exerciseId: string) => number;
  excluded: ReadonlySet<string>;
  prescription: GoalPrescription;
  withRir: boolean;
  /** The same request with the same seed gives the same workout. */
  seed: number;
  /** Time kept free for something else, in seconds. */
  reservedSeconds: number;
  /** Exercises planned before sets are added, and at most. */
  exerciseCount: number;
  maxExercises: number;
}

/** A lift and the muscle it was chosen for. */
export interface Pick {
  exercise: LiftExercise;
  muscle: string;
}

export const isBigLift = ({ exercise }: Pick): boolean => isCompoundFamily(movementOf(exercise));

const STAPLE_ENOUGH = 1.2;
/** What six sessions of an exercise add: enough to put a plain one on a par with a staple. */
const KNOWN_BONUS = 0.8;
const REPEAT_PENALTY = 0.35;
/** The fastest slot there is: two brisk sets. */
const CHEAPEST_SLOT_SECONDS = 270;

/** An exercise that could be chosen, with what choosing looks at. */
interface Option {
  exercise: LiftExercise;
  family: string;
  isCompound: boolean;
  loading: string | null;
  staple: number;
}

interface Chosen extends Option {
  muscle: string;
  warmups: number;
  working: number;
}

function optionsOf({ exercises, use, excluded, gym }: LiftsRequest): Option[] {
  const items = gym === null ? null : gymItemsOf(gym.equipment);
  const canDo = (exercise: LiftExercise) =>
    gym === null ||
    (gymFitOf(exercise, items) === 'possible' && hasKettlebellsFor(exercise, gym.weights));
  return browsable([...exercises], new Set(use.keys()))
    .filter(
      (exercise) =>
        !excluded.has(exercise.id) &&
        isStrengthExercise(exercise) &&
        exercise.primary_muscles.length > 0 &&
        canDo(exercise),
    )
    .sort((a, b) => (a.id < b.id ? -1 : 1))
    .map((exercise) => {
      const family = movementOf(exercise);
      return {
        ...{ exercise, family, isCompound: isCompoundFamily(family) },
        loading: equipmentClassOf(exercise),
        staple: stapleScore(exercise),
      };
    });
}

/** The fresher and more important first: a need loses up to two thirds of its weight as it tires. */
function byWeight(needs: readonly FocusNeed[], freshnessOf: FreshnessOf): FocusNeed[] {
  return needs
    .map((need, index) => ({
      need,
      weight:
        ((needs.length - index) / needs.length) *
        (0.35 + 0.65 * freshestOf(need.muscles, freshnessOf)),
    }))
    .sort((a, b) => b.weight - a.weight)
    .map(({ need }) => need);
}

const bigFirst = <T extends { isCompound: boolean }>(lifts: readonly T[]): T[] => [
  ...lifts.filter((lift) => lift.isCompound),
  ...lifts.filter((lift) => !lift.isCompound),
];

/** The lifts of a workout while they are chosen. */
class Lifts {
  readonly chosen: Chosen[] = [];
  private readonly options: readonly Option[];
  private readonly random: DartRandom;
  private readonly needs: readonly FocusNeed[];
  private readonly tried = new Set<FocusNeed>();
  private left: number;

  constructor(private readonly request: LiftsRequest) {
    this.options = optionsOf(request);
    this.random = new DartRandom(request.seed);
    this.needs = byWeight(request.needs, request.freshnessOf);
    this.left = request.minutes * 60 - request.reservedSeconds;
  }

  /**
   * An exercise for each need that still fits the time at its fewest sets. Needs not tried yet come
   * first, so a second round starts where the first one stopped.
   */
  addExercises(upTo: number): void {
    for (const need of this.untriedFirst()) {
      if (this.chosen.length >= upTo || this.left < CHEAPEST_SLOT_SECONDS) return;
      this.tried.add(need);
      const found = this.optionFor(need);
      if (found !== null) this.addThatFits(found.option, found.muscle);
    }
  }

  /** One exercise whatever the time, when nothing fitted it. */
  addOne(): void {
    for (const need of this.untriedFirst()) {
      const found = this.optionFor(need);
      if (found === null) continue;
      if (!this.addThatFits(found.option, found.muscle)) this.add(found.option, found.muscle, 0);
      return;
    }
  }

  /** One more set per exercise, the big lifts first, round after round while the time lasts. */
  addSets(upTo: number): void {
    let isAdding = true;
    while (isAdding) {
      isAdding = false;
      for (const lift of bigFirst(this.chosen)) {
        if (lift.working >= upTo) continue;
        const { warmups, working } = lift;
        const cost = this.costOf(lift, warmups, working + 1) - this.costOf(lift, warmups, working);
        if (cost > this.left) continue;
        lift.working += 1;
        this.left -= cost;
        isAdding = true;
      }
    }
  }

  private untriedFirst(): FocusNeed[] {
    return [
      ...this.needs.filter((need) => !this.tried.has(need)),
      ...this.needs.filter((need) => this.tried.has(need)),
    ];
  }

  private optionFor(need: FocusNeed): { option: Option; muscle: string } | null {
    const muscle = this.freshest(need.muscles);
    const option = this.pick(muscle, need);
    return option === null ? null : { option, muscle };
  }

  /** With its warm-ups when they fit, else without. */
  private addThatFits(option: Option, muscle: string): boolean {
    const warmups = [this.warmupsFor(option, muscle), 0].find(
      (count) => this.costOf(option, count, MIN_SETS) <= this.left,
    );
    if (warmups === undefined) return false;
    this.add(option, muscle, warmups);
    return true;
  }

  private add(option: Option, muscle: string, warmups: number): void {
    this.chosen.push({ ...option, muscle, warmups, working: MIN_SETS });
    this.left -= this.costOf(option, warmups, MIN_SETS);
  }

  /** Before big lifts only: two for the first with time for them, one for another part of the body. */
  private warmupsFor({ isCompound }: Option, muscle: string): number {
    if (!isCompound) return 0;
    const isLong = this.request.minutes >= 45;
    const big = this.chosen.filter((lift) => lift.isCompound);
    if (big.length === 0) return isLong ? 2 : 1;
    const isWarm = big.some((lift) => muscleRegionOf(lift.muscle) === muscleRegionOf(muscle));
    return isLong && !isWarm ? 1 : 0;
  }

  private costOf({ exercise }: Option, warmups: number, working: number): number {
    const { prescription, withRir } = this.request;
    return estimateSlotSeconds(newSlot('', exercise, prescription, { warmups, working, withRir }));
  }

  private freshest([first, ...others]: FocusNeed['muscles']): string {
    const { freshnessOf } = this.request;
    return others.reduce(
      (best, muscle) => (freshnessOf(muscle) > freshnessOf(best) + 0.1 ? muscle : best),
      first,
    );
  }

  /** The best exercise for a muscle not chosen yet: of the wanted movement, else of any. */
  private pick(muscle: string, need: FocusNeed): Option | null {
    const taken = new Set(this.chosen.map(({ exercise }) => exercise.id));
    const forMuscle = this.options.filter(
      ({ exercise }) =>
        !taken.has(exercise.id) &&
        exercise.primary_muscles.some((m) => muscleMatches(muscle, m) || muscleMatches(m, muscle)),
    );
    const isStaple = (option: Option) => option.staple >= STAPLE_ENOUGH;
    const wanted = forMuscle.filter((option) => need.families.includes(option.family));
    // Where the gym has only oddities of the movement, a staple of a like one serves better.
    const alike = wanted.some(isStaple)
      ? wanted
      : [
          ...wanted,
          ...forMuscle.filter((o) => isStaple(o) && o.isCompound === isCompoundNeed(need)),
        ];
    let best: { option: Option; score: number } | null = null;
    for (const option of alike.length > 0 ? alike : forMuscle) {
      const score = this.scoreOf(option);
      if (best === null || score > best.score) best = { option, score };
    }
    return best?.option ?? null;
  }

  /** A staple the lifter knows scores highest; the seed moves every score a little. */
  private scoreOf({ exercise, family, loading, staple }: Option): number {
    const { use, appeal } = this.request;
    const sessions = use.get(exercise.id)?.sessions ?? 0;
    const repeats = this.chosen.some((lift) => lift.family === family && lift.loading === loading);
    return (
      staple +
      appeal(exercise.id) +
      (Math.min(sessions, 6) / 6) * KNOWN_BONUS +
      this.random.nextDouble() * 0.3 -
      (repeats ? REPEAT_PENALTY : 0)
    );
  }
}

/** The lifts for the needs of a request, the big ones first, each with its slot. */
export function chooseLifts(request: LiftsRequest): { slots: Slot[]; picks: Pick[] } {
  const { prescription, withRir, exerciseCount, maxExercises } = request;
  const lifts = new Lifts(request);
  // Enough exercises for the time first, each at its fewest sets; then sets; then, where the gym
  // left a need unmet, more exercises.
  lifts.addExercises(exerciseCount);
  lifts.addSets(prescription.defaultSets);
  lifts.addExercises(maxExercises);
  lifts.addSets(prescription.defaultSets);
  lifts.addSets(prescription.maxSets);
  if (lifts.chosen.length === 0) lifts.addOne();
  const chosen = bigFirst(lifts.chosen);
  return {
    slots: chosen.map(({ exercise, warmups, working }, index) =>
      newSlot(`s${index + 1}`, exercise, prescription, { warmups, working, withRir }),
    ),
    picks: chosen.map(({ exercise, muscle }) => ({ exercise, muscle })),
  };
}
