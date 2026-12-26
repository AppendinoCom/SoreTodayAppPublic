/// Weight tips: what to put on the bar for each set of a slot.
///
/// ```dart
/// final history = await tipsRepository.load({slot.exerciseId},
///     exceptWorkoutId: workout.id);
/// final tips = suggestSlot(
///   slot: slot,
///   prefs: prefs,
///   now: clock(),
///   logged: setsLoggedForTheSlotToday,
///   history: history.of(slot.exerciseId, slotId: slot.id),
///   lastTrainedAt: history.lastTrainedAt,
///   bar: detectBarKind(exercise.storedName, equipment: exercise.equipment),
/// );
/// tips.sets[i]        // the tip of slot.sets[i], or null
/// tips.deloadRir      // banner: deload
/// tips.breakDays      // banner: break in training
/// ```
///
/// Everything is pure: the clock, the history and the settings come in as
/// arguments, weights are kilograms, and a tip carries a [TipReason] and
/// numbers, never a text. Call it again whenever a set is logged; the tips
/// of the following sets change with what was done.
///
/// ## The rules, in order
///
/// **0. When there are no tips.** Tips are switched off
/// (`AppPrefs.showProgressTips`), or the slot is logged as text or time.
/// A set gets no tip (`null`) while nothing is known to base one on.
///
/// **1. What counts as "last time"** (`ExerciseHistory.best`). For each
/// set, by its type and index: the heaviest earlier set, then the one with
/// most reps, then the most recent. Not counted: the current workout, sets
/// without a weight, deload sets (logged RIR 3 or more) and everything
/// before the progress reference ("use as new reference": the session it
/// was taken on and later ones count), nor sets no lifter could have done
/// (`withoutOutliers`: a weighted set of over 100 reps, or one more than
/// three times the median weight or reps of the exercise's other sets of
/// its kind). `TrainingHistory.of` narrows the history to the slot when
/// the exercise was already trained in it.
///
/// **2. Rounding** (`WeightGrid`). Every suggested weight is a multiple of
/// the lifter's step (`WeightUnit.step`: 2.5 kg or 5 lb, counted in the
/// lifter's own unit) or, when the bar is known, a weight the lifter's
/// plates can make. "One step" below is that step.
///
/// **3. Deload** (the highest target RIR of the working sets is 3 or
/// more, and the program week is easier than the week before or named a
/// deload: `isDeloadWeek`; the first week of a program never is one). Working sets: a share of the best earlier weight by the set's
/// own RIR (3: 80 %, 4: 70 %, 5+: 60 %), reason `deload`. Warm-ups are
/// scaled by the share of the highest RIR. Nothing else applies.
///
/// **4. Break** (more than 10 whole days since any set was logged, and
/// not a deload). The history tip is the last weight again, reason
/// `afterBreak`; warm-ups are counted from that weight without projecting
/// it up, and today's warm-ups do not raise anything. What the lifter does
/// today (rule 6) still counts.
///
/// **4a. Readiness** (`readiness_tips.dart`, docs/wellness/READINESS_PLAN.md
/// §11.4.2; `ease` from the workout's mark, not a deload or an intro
/// week). Kept (`hold`) or lighter (`lighter`): a history or rule tip that
/// would raise the weight, reps or time is last time's instead, reason
/// `readinessHold`; on a lighter day a working set without a target RIR
/// goes at about 95 % of it (never under 90 %), reason
/// `readinessLighter`, and a rule's *one more rep* is last time's reps.
/// Warm-ups count from the first working tip. Today's sets (rule 6) still
/// raise the weight on a hold day; on a lighter day they keep or lower it.
///
/// **5. Warm-ups** (`warmupTips`). A warm-up the lifter already did at
/// that position (the n-th warm-up) follows the latest one, from a normal
/// week while there is one (`warmupHistory`): their reps, and their weight
/// moved in proportion to the working weight, from that day's first
/// working set to today's tip for it (unchanged while the move is under
/// half a step). Any other is a share of the weight expected for the
/// first working set: 1 set 60 %; 2 sets 50/70 %; 3 sets 45/65/85 %;
/// 4 or more 45/60/75/85 %, with reps 6-10, 4-6, 3-5 (3-4 of three), 2-4.
/// The expected weight is the best earlier weight of the first working
/// set, or, when its top reps were reached, the Epley weight for those top
/// reps. Once a warm-up is logged more than 10 % away from its tip, the
/// later warm-ups are rescaled by that ratio (`warmupAdjusted`).
///
/// **6. Working sets, from today** (highest priority). From the last
/// working set logged before this one, when both have the same rep range:
/// - reps over its range: the Epley weight for this set's top reps, taken
///   down 2.5 % per RIR when the target RIR is 2 or more, at least one
///   step up (`sessionIncrease`);
/// - reps under its range: one step lighter per missing rep on a compound
///   lift, half a step on an isolation lift, never under 80 % of the
///   weight just used (`sessionDecrease`);
/// - reps inside the range: the same weight if it was heavier than this
///   set's best (`sessionCarry`); one step up if the top was hit exactly
///   (`sessionTopHit`); otherwise the same weight, aiming for the top
///   (`aimHigher`).
///
/// **7. Working sets, from history.** From the best earlier performance of
/// the set:
/// - top of the range reached: the Epley weight for the top reps, at least
///   one step and at most four steps up (`historyIncrease`);
/// - under the range: one step down (`historyDecrease`);
/// - inside the range: the same weight, aim for the top (`aimHigher`).
///
/// When every working set has RIR 0 and the same rep range, all of them
/// take the heaviest of these weights (`syncedToHeaviest`).
///
/// **8. Working sets, from today's warm-ups.** If the last logged warm-up
/// was more than 10 % heavier or lighter than expected (the lifter's own
/// warm-up of before, moved with rule 7's weight, or its share), that
/// ratio moves
/// the working weights: on top of a history increase only when it asks for
/// more (`warmupIncrease`); in place of an "aim higher" tip when the
/// change is over 5 % (`warmupIncrease` / `warmupDecrease`, softened to
/// 90 % of the change at RIR 2); and for a first set without history
/// (`warmupBased`).
///
/// **9. Set extensions** (`extensionTips`: drop sets, partials, holds,
/// myo-reps). The weight of the set before, changed by the planned
/// `weightChange` (`-25%` twice gives 75 % and 56 %); the chain starts at
/// the last working set, logged or suggested. A drop set without a
/// `weightChange` takes off a quarter of the working weight each time.
/// Reason `derived`, RIR 0 unless planned otherwise.
///
/// A working set without a target RIR is treated as RIR 2 in rules 6 and
/// 8, as in the old app. A compound lift is one that rests two minutes or
/// more ([isCompoundSlot]).
///
/// **10. A progression rule** (`ProgressionRule`, the slot's own or the
/// routine's, see `ruleOf`). When the slot follows one and the rule has
/// something to say (`nextRuleStep`), it takes the place of rules 6 to 8:
/// every working set gets what the rule asks for (`ruleTips`), and the
/// warm-ups count from that weight. A deload (rule 3) still wins; after a
/// break (rule 4) the rule's increase is held back. Without history the
/// rules above apply as they are. An exercise logged by time gets tips
/// only from [ProgressionRule.time].
///
/// **11. A bodyweight exercise with no added weight** (`isBodyweight`,
/// see `withBodyweightTips`). Rules 5 to 8 need a weight; a working set
/// they leave empty gets one rep more than its best earlier reps without
/// weight (reason `aimHigher`, no weight), the same reps after a break,
/// nothing in a deload or an intro week. Sets done with added weight go
/// by the rules above.
///
/// **12. A percentage of the one-rep max** (`percentTips`, `max` from
/// `percentLoadOf`). A set planned as one goes at what it comes to, taken
/// down to a weight that can be loaded, over every rule above but the
/// lighter day of 4a; none while the maximum is not known. The warm-ups
/// lead up to it, and a deload takes nothing more off it. An exercise with
/// such a working set follows no progression rule (10): its other sets go
/// by their own history.
library;

import '../gym/gym_loads.dart';
import '../model/planned_set.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import '../plates/bar_kind.dart';
import '../plates/plate_loading.dart';
import '../progression/next_step.dart';
import '../progression/progression_rule.dart';
import '../progression/rule_of.dart';
import '../settings/app_prefs.dart';
import '../wellness/workout_readiness.dart';
import 'deload_week.dart';
import 'extension_tips.dart';
import 'percent_tips.dart';
import '../progression/rule_step.dart';
import 'bodyweight_tips.dart';
import 'rule_tips.dart';
import 'tip.dart';
import 'tip_context.dart';
import 'tip_history.dart';
import 'warmup_tips.dart';
import 'weight_grid.dart';
import 'working_tips.dart';

export 'deload_week.dart' show WeekEffort, weekEffortOf;
export 'tip.dart';
export 'tip_history.dart';
export 'weight_grid.dart';

/// The tips of a slot of a workout, by the lifter's settings.
///
/// [logged] are the sets of the slot logged in the current workout,
/// [history] its past (see `TrainingHistory.of`), [lastTrainedAt] the last
/// set of any exercise before this workout. With a [bar], weights are
/// rounded to what the lifter's plates can load on it; without one, to the
/// step of the lifter's unit; [steps], the weights the gym has for the
/// exercise, win over both. [routineRule] is the progression rule of the
/// routine the slot belongs to; the slot's own wins over it. [ease] is
/// how the workout is eased for the day's Readiness (rule 4a), [max] the
/// one-rep max its percentages count from (rule 12).
SlotTips suggestSlot({
  required Slot slot,
  required AppPrefs prefs,
  required DateTime now,
  List<LoggedSet> logged = const [],
  ExerciseHistory history = const ExerciseHistory(),
  DateTime? lastTrainedAt,
  BarKind? bar,
  WeightSteps? steps,
  WeekEffort week = WeekEffort.none,
  ProgressionRule? routineRule,
  bool isBodyweight = false,
  ReadinessEase ease = ReadinessEase.none,
  double? max,
}) {
  final rule = ruleOf(slot, routine: routineRule);
  final timed = rule == ProgressionRule.time;
  if (!prefs.showProgressTips ||
      (slot.inputMode != SetInputMode.numeric && !timed)) {
    return SlotTips.none;
  }
  return suggestSets(
    plan: slot.sets,
    grid: tipGrid(prefs, bar: bar, steps: steps),
    now: now,
    logged: logged,
    history: history,
    lastTrainedAt: lastTrainedAt,
    isCompound: isCompoundSlot(slot),
    week: week,
    rule: rule,
    isBodyweight: isBodyweight,
    ease: ease,
    max: max,
  );
}

/// The weights the tips of an exercise name: the lifter's plates on
/// [bar], the gym's [steps], the step and unit they picked. The watch's
/// weight wheel walks the same grid, so it offers what the tips do.
WeightGrid tipGrid(AppPrefs prefs, {BarKind? bar, WeightSteps? steps}) =>
    WeightGrid(
      prefs.weightUnit,
      loading: bar == null ? null : PlateLoading.of(bar, prefs.plates),
      steps: steps,
      choice: prefs.weightStep,
    );

/// The tips for the planned sets of one exercise: one per set of [plan],
/// in plan order, following [rule]. See the rules at the top of this file.
SlotTips suggestSets({
  required List<PlannedSet> plan,
  required WeightGrid grid,
  required DateTime now,
  List<LoggedSet> logged = const [],
  ExerciseHistory history = const ExerciseHistory(),
  DateTime? lastTrainedAt,
  bool isCompound = false,
  WeekEffort week = WeekEffort.none,
  ProgressionRule rule = ProgressionRule.none,
  bool isBodyweight = false,
  ReadinessEase ease = ReadinessEase.none,
  double? max,
}) {
  TipContext contextWith(double? ruleWeight) => TipContext(
    plan: plan,
    logged: logged,
    history: history,
    grid: grid,
    now: now,
    lastTrainedAt: lastTrainedAt,
    isCompound: isCompound,
    week: week,
    ruleWeight: ruleWeight,
    ease: ease,
    max: max,
  );
  var context = contextWith(null);
  final hasPercent = context.working.any((set) => set.percent != null);
  final step = context.easyWeek != null || hasPercent
      ? null
      : nextRuleStep(
          rule: rule,
          working: context.working,
          history: history,
          grid: grid,
        );
  if (rule == ProgressionRule.time) {
    return step == null ? SlotTips.none : _timedTips(plan, context, step);
  }
  if (step != null) {
    context = contextWith(
      ruleWarmupWeight(step, held: context.breakDays != null || context.eased),
    );
  }
  final weighted = step == null
      ? workingTips(context)
      : ruleTips(context, step);
  // A bodyweight exercise done with no added weight progresses by reps.
  final working = withPercentTips(
    context,
    context.working,
    isBodyweight && step == null
        ? withBodyweightTips(context, weighted)
        : weighted,
  );
  // On a Readiness day the warm-ups lead up to the weight kept or eased.
  final first = working.firstOrNull?.weight;
  final warmups = withPercentTips(
    context,
    context.warmups,
    warmupTips(
      context.eased && first != null ? contextWith(first) : context,
      working: first,
    ),
  );
  final extensions = extensionTips(context, working);
  var warmup = 0;
  var work = 0;
  var extension = 0;
  return SlotTips(
    sets: [
      for (final set in plan)
        switch (set.type) {
          SetType.warmup => warmups[warmup++],
          SetType.working => working[work++],
          _ => extensions[extension++],
        },
    ],
    deloadRir: context.easyWeek == null
        ? null
        : highestWorkingRir(context.working),
    easyWeek: context.easyWeek,
    breakDays: context.breakDays,
    isCompound: isCompound,
  );
}

/// An exercise logged by time has tips only for its working sets: the time
/// [ProgressionRule.time] asks for.
SlotTips _timedTips(List<PlannedSet> plan, TipContext context, RuleStep step) {
  final working = ruleTips(context, step);
  var index = 0;
  return SlotTips(
    sets: [
      for (final set in plan)
        set.type == SetType.working ? working[index++] : null,
    ],
    breakDays: context.breakDays,
  );
}

final _restNumber = RegExp(r'(\d+(?:[.,]\d+)?)');
final _restInSeconds = RegExp(r'\d\s*(s|sec|secs|seconds)\b');

/// Whether a slot counts as a compound lift: one that rests two minutes or
/// more. Read from the plan's rest text (`2-3 min`), or else from the rest
/// of the first working set.
///
/// The old app read `0.5-1 min` as five minutes; here it is half a minute.
bool isCompoundSlot(Slot slot) {
  final note = slot.restNote?.toLowerCase();
  final number = note == null ? null : _restNumber.firstMatch(note)?.group(1);
  if (number != null) {
    final rest = double.parse(number.replaceAll(',', '.'));
    return _restInSeconds.hasMatch(note!) ? rest >= 120 : rest >= 2;
  }
  for (final set in slot.sets) {
    if (set.type == SetType.working) return (set.restSeconds ?? 0) >= 120;
  }
  return false;
}
