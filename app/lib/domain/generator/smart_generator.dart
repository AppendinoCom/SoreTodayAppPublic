import '../bands/band_smart.dart';
import '../gym/gym.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import '../profile/exercise_preference.dart';
import '../profile/training_profile.dart';
import '../recovery/recovery.dart';
import '../wellness/readiness_plan_rules.dart';
import 'ahead_plan.dart';
import 'conditioning.dart';
import 'exercise_appeal.dart';
import 'exercise_use.dart';
import 'goal_prescription.dart';
import 'load_advice.dart';
import 'session_target.dart';
import 'slot_edits.dart';
import 'smart_readiness.dart';
import 'smart_workout.dart';
import 'workout_focus.dart';
import 'workout_generator.dart';

/// Everything a smart workout is made from. Nothing here reads a clock or
/// a random source: the same request gives the same workout.
class SmartRequest {
  const SmartRequest({
    required this.exercises,
    required this.workouts,
    required this.now,
    required this.minutes,
    this.profile = const TrainingProfile(),
    this.preferences = const ExercisePreferences(),
    this.choice = const AutoSession(),
    this.gym,
    this.recovery,
    this.seed = 0,
    this.grid = plainGrid,
    this.barWeight = 20,
    this.conditioning = const DefaultConditioning(),
    this.cardio = CardioBlockChoice.auto,
    this.routineId = 'smart',
    this.ahead = AheadAdjustment.none,
    this.readiness = ReadinessAdjustment.none,
  });

  /// Every exercise the app knows, by id.
  final Map<String, Exercise> exercises;

  /// The whole training log.
  final List<Workout> workouts;
  final DateTime now;

  /// The time the lifter has today.
  final int minutes;
  final TrainingProfile profile;
  final ExercisePreferences preferences;
  final SessionChoice choice;

  /// Only exercises this gym is known to allow are used.
  final Gym? gym;

  /// How fresh each muscle is; without it all are.
  final RecoveryState? recovery;
  final int seed;

  /// The weights the lifter can load for an exercise.
  final LoadGrid grid;
  final double barWeight;
  final ConditioningPlanner conditioning;

  /// The cardio block the lifter asked for.
  final CardioBlockChoice cardio;

  /// What the plans of the next days ask of today ([aheadOf]).
  final AheadAdjustment ahead;

  /// What the day's Readiness answer asks of today (READINESS_PLAN.md
  /// §11.6): weights held, or a lighter session.
  final ReadinessAdjustment readiness;
  final String routineId;
}

/// From this many minutes down, or for fat loss, the small lifts are
/// done in supersets.
const supersetMinutes = 40;

/// A session is over the time when its estimate passes it by more than
/// this many seconds.
const _slackSeconds = 60;

/// A session for today, Fitbod style.
///
/// The muscles come from the choice: for "auto" the day of the split
/// whose muscles are freshest and furthest behind on their weekly sets.
/// The goal and level decide reps, rest, effort and sets; the lifter's
/// favourites, "less often" and "never" marks and their taste for variety
/// move the choice of exercises; the gym decides what is possible.
/// A short session pairs its small lifts in supersets; the session is
/// trimmed until its estimate fits the time. Each exercise gets a weight
/// from the lifter's own log.
SmartWorkout generateSmartWorkout(SmartRequest request) {
  final profile = request.profile;
  final ahead = request.ahead;
  final real = request.recovery ?? RecoveryState.fresh(request.now);
  // The plans ahead make the spared muscles look less fresh to the
  // choice; what the lifter is shown stays how fresh they really are.
  final recovery = ahead.applyTo(real);
  final prescription = prescriptionFor(profile.goal, profile.level);
  final target = _shownFresh(
    targetSession(
      choice: request.choice,
      profile: profile,
      recovery: recovery,
      weeklySets: weeklySetsOf(
        request.workouts,
        request.exercises,
        request.now,
      ),
      weeklyTarget: prescription.weeklySets,
    ),
    real,
  );
  final use = exerciseUse(request.workouts);
  final appeal = ExerciseAppeal(
    preferences: request.preferences,
    variety: profile.variety,
    use: use,
    now: request.now,
  );
  final blockRequest = ConditioningRequest(
    profile: profile,
    sessionMinutes: request.minutes,
    gym: request.gym,
    recovery: recovery,
    choice: request.cardio == CardioBlockChoice.auto
        ? ahead.cardio ?? request.cardio
        : request.cardio,
    focus: target.focus,
  );
  final conditioning = request.conditioning.plan(blockRequest);
  final supersets =
      request.minutes <= supersetMinutes ||
      profile.goal == TrainingGoal.loseFat;
  final count = smartExerciseCount(
    request.minutes - (conditioning?.minutes ?? 0),
    prescription,
    supersets: supersets,
  );
  // Supersets save time, so a session with them is planned a little
  // longer and then trimmed back to what really fits.
  final planned = generateWorkout(
    GeneratorRequest(
      exercises: request.exercises.values,
      minutes: supersets ? (request.minutes * 1.2).round() : request.minutes,
      focus: target.focus ?? WorkoutFocus.auto,
      needs: target.needs,
      gym: request.gym,
      recovery: recovery,
      use: use,
      seed: request.seed,
      withRir: profile.prescribeRir,
      routineId: request.routineId,
      workingSet: (exercise) =>
          goalWorkingSet(exercise, prescription, withRir: profile.prescribeRir),
      appeal: appeal.of,
      excluded: appeal.excluded,
      defaultSets: prescription.defaultSets,
      maxSets: prescription.maxSets,
      reservedSeconds: conditioning?.seconds ?? 0,
      exerciseCount: count,
      maxExercises: count + _extraLifts,
    ),
  );
  final generated = planned.routine.slots;
  var slots = [
    for (final (index, slot) in generated.indexed)
      _aheadSets(ahead, slot, planned.picks[index].muscle, index, prescription),
  ];
  if (supersets) {
    slots = pairSupersets(
      slots,
      request.exercises,
      switchSeconds: supersetSwitchSeconds,
      compounds: profile.goal != TrainingGoal.getStronger,
    );
  }
  final budget = request.minutes * 60 - (conditioning?.seconds ?? 0);
  final picks = [...planned.picks];
  slots = _fitTo(slots, picks, budget);
  final banded = withSmartBands(
    slots: slots,
    picked: [for (final pick in picks) pick.exercise],
    catalogue: request.exercises,
    workouts: request.workouts,
    gym: request.gym,
  );
  slots = banded.slots;
  final eased = _readinessOf(
    request,
    slots: slots,
    picks: picks,
    generated: generated,
    muscles: [for (final pick in planned.picks) pick.muscle],
    prescription: prescription,
    block: conditioning,
    blockRequest: blockRequest,
  );
  slots = eased.slots;
  final advisor = LoadAdvisor(
    workouts: request.workouts,
    exercises: request.exercises,
    now: request.now,
    level: profile.level,
    grid: request.grid,
    barWeight: request.barWeight,
  );
  final routine = Routine(id: request.routineId, name: '', slots: slots);
  return SmartWorkout(
    target: target,
    routine: routine,
    picks: [
      for (final (index, pick) in picks.indexed)
        SmartPick(
          exercise: banded.exercises[index],
          muscle: pick.muscle,
          // A band picked per set is no weight to suggest.
          load: slots[index].inputMode == SetInputMode.choice
              ? null
              : advisor.suggest(
                  banded.exercises[index],
                  [
                    for (final set in slots[index].sets)
                      if (set.type == SetType.working) set,
                  ],
                  rule: prescription.rule,
                  ease: request.readiness.level,
                ),
        ),
    ],
    prescription: prescription,
    withRir: profile.prescribeRir,
    minutes: request.minutes,
    conditioning: eased.block,
    ahead: ahead,
    readiness: eased.readiness,
  );
}

/// The finished [slots] and [block] as the day's Readiness asks
/// (READINESS_PLAN.md §11.6). Hold changes nothing here (the weights are
/// held where they are suggested). Lighter cuts the working sets after
/// the workout is made and fitted, so no lift is added for the time
/// freed and the lifts and exercises stay; the plans ahead's own cut of a
/// lift and Readiness's are not both taken ([lighterSetCounts]), and
/// their `harder` is left out. A block after the lifting becomes zone 2
/// of at most [ReadinessPlanRules.smartLowBlockMinutes]; a warm-up stays,
/// and no block stays none.
({List<Slot> slots, ConditioningBlock? block, SmartReadiness readiness})
_readinessOf(
  SmartRequest request, {
  required List<Slot> slots,
  required List<GeneratedPick> picks,
  required List<Slot> generated,
  required List<String> muscles,
  required GoalPrescription prescription,
  required ConditioningBlock? block,
  required ConditioningRequest blockRequest,
}) {
  final adjustment = request.readiness;
  if (!adjustment.lighter) {
    return (
      slots: slots,
      block: block,
      readiness: SmartReadiness(adjustment: adjustment),
    );
  }
  final cut = lighterSlots(
    slots: slots,
    small: [for (final pick in picks) !pick.isCompound],
    raw: {for (final slot in generated) slot.id: workingSetsOf(slot)},
    aheadOnly: {
      for (final (index, slot) in generated.indexed)
        slot.id: request.ahead.setsFor(
          muscles[index],
          workingSetsOf(slot),
          // Not leading: `harder` does not apply on a lighter day.
          leading: false,
          max: prescription.maxSets,
        ),
    },
    adjustment: adjustment,
  );
  if (block == null || block.placement == CardioBlockPlacement.warmUp) {
    return (slots: cut.slots, block: block, readiness: cut.readiness);
  }
  final easy = request.conditioning.plan(
    blockRequest.easyAtMost(ReadinessPlanRules.smartLowBlockMinutes),
  );
  return (
    slots: cut.slots,
    block: easy ?? block,
    readiness: cut.readiness.copyWith(blockBefore: () => block),
  );
}

/// [target] with each muscle as fresh as [real] says.
SessionTarget _shownFresh(SessionTarget target, RecoveryState real) =>
    SessionTarget(
      focus: target.focus,
      needs: target.needs,
      targets: [
        for (final t in target.targets)
          TargetMuscle(
            muscle: t.muscle,
            freshness: real.freshnessOf(t.muscle),
            weeklySets: t.weeklySets,
            weeklyTarget: t.weeklyTarget,
            lastTrainedAt: t.lastTrainedAt,
          ),
      ],
    );

/// [slot] with the working sets the plans ahead allow
/// ([AheadAdjustment.setsFor]): the first two lifts lead.
Slot _aheadSets(
  AheadAdjustment ahead,
  Slot slot,
  String muscle,
  int index,
  GoalPrescription prescription,
) {
  final working = slot.sets.where((s) => s.type == SetType.working).length;
  final sets = ahead.setsFor(
    muscle,
    working,
    leading: index < 2,
    max: prescription.maxSets,
  );
  return sets == working || working == 0 ? slot : withWorkingCount(slot, sets);
}

/// [slots] trimmed until they take at most [budget] seconds. In turn: a
/// working set off the lift with the most (small lifts first), down to
/// [_keptSets] each; then the last small lift (or, with none, the last
/// lift) goes while more than three lifts are left; then sets again down to [smartMinSets]; then the last
/// lift goes. A short session thus keeps fewer lifts done properly rather
/// than many lifts with token sets. [picks] loses what the slots lose.
/// Two exercises always stay.
List<Slot> _fitTo(List<Slot> slots, List<GeneratedPick> picks, int budget) {
  var fitted = [...slots];
  bool over() =>
      smartRoutineSeconds(Routine(id: '', name: '', slots: fitted)) >
      budget + _slackSeconds;
  void drop(int index) {
    fitted.removeAt(index);
    picks.removeAt(index);
    fitted = tidySupersets(fitted);
  }

  bool trimTo(int floor) {
    final index = _toTrim(fitted, picks, floor);
    if (index == null) return false;
    fitted[index] = withWorkingCount(
      fitted[index],
      _working(fitted[index]) - 1,
    );
    return true;
  }

  while (over()) {
    if (trimTo(_keptSets)) continue;
    final small = picks.lastIndexWhere((p) => !p.isCompound);
    final last = small >= 0 ? small : fitted.length - 1;
    if (fitted.length > 3) {
      drop(last);
      continue;
    }
    if (trimTo(smartMinSets)) continue;
    if (fitted.length <= 2) break;
    drop(last);
  }
  return fitted;
}

/// How many lifts a session of [minutes] starts from: as many as get
/// [_keptSets] working sets each at the big lifts' rest (supersets halve
/// the rest), never more than [exerciseCountFor] the time.
int smartExerciseCount(
  int minutes,
  GoalPrescription prescription, {
  required bool supersets,
}) {
  // Big lifts set the pace: their rest, warm-ups and set-up.
  final rest = prescription.compoundRest;
  final perSet = (supersets ? rest / 2 : rest) + _workSeconds;
  final fits = (minutes * 60 / (_keptSets * perSet)).floor();
  return fits.clamp(2, exerciseCountFor(minutes));
}

/// Lifts added past [smartExerciseCount] for needs still open when the
/// sets are in and time is left.
const _extraLifts = 2;

/// Roughly how long one working set takes besides the rest, warm-ups
/// and set-up included.
const _workSeconds = 60;

/// Working sets a lift keeps before the session drops a small lift.
const _keptSets = 3;

int _working(Slot slot) =>
    slot.sets.where((s) => s.type != SetType.warmup).length;

/// The slot to take a working set off, keeping at least [floor]: the one
/// with the most, small lifts before big ones; `null` when none is left.
int? _toTrim(List<Slot> slots, List<GeneratedPick> picks, int floor) {
  for (final compound in [false, true]) {
    int? trim;
    for (final (index, slot) in slots.indexed) {
      if (picks[index].isCompound != compound) continue;
      if (_working(slot) <= floor) continue;
      if (trim == null || _working(slot) > _working(slots[trim])) {
        trim = index;
      }
    }
    if (trim != null) return trim;
  }
  return null;
}
