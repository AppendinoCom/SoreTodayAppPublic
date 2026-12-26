import 'dart:math' as math;

import '../gym/gym.dart';
import '../gym/gym_fit.dart';
import '../gym/kettlebell_pairs.dart';
import '../library/exercise_rank.dart';
import '../library/library_seed.dart';
import '../library/movement.dart';
import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../plan/day_estimate.dart';
import '../recovery/recovery.dart';
import 'exercise_use.dart';
import 'generated_workout.dart';
import 'prescription.dart';
import 'workout_focus.dart';

export 'generated_workout.dart';

/// What a workout is generated from.
class GeneratorRequest {
  const GeneratorRequest({
    required this.exercises,
    required this.minutes,
    this.focus = WorkoutFocus.auto,
    this.gym,
    this.recovery,
    this.use = const {},
    this.seed = 0,
    this.withRir = false,
    this.routineId = 'generated',
    this.needs,
    this.workingSet,
    this.appeal,
    this.excluded = const {},
    this.defaultSets = defaultWorkingSets,
    this.maxSets = maxWorkingSets,
    this.reservedSeconds = 0,
    this.exerciseCount,
    this.maxExercises,
  });

  /// Everything the app knows; deleted exercises are never used.
  final Iterable<Exercise> exercises;

  /// The time the lifter has.
  final int minutes;
  final WorkoutFocus focus;

  /// Only exercises this gym is known to allow are used; without a gym,
  /// every exercise is.
  final Gym? gym;

  /// How fresh each muscle is; without it all are.
  final RecoveryState? recovery;

  /// What the lifter has trained before.
  final Map<String, ExerciseUse> use;

  /// The same request with the same seed gives the same workout; another
  /// seed shuffles the choice of exercises.
  final int seed;

  /// Whether working sets get a target RIR. Off unless the lifter asks.
  final bool withRir;
  final String routineId;

  /// What to fill, in order, in place of what [focus] asks for.
  final List<FocusNeed>? needs;

  /// The working set of an exercise; by default [workingSetFor].
  final PlannedSet Function(Exercise exercise)? workingSet;

  /// Added to the score of an exercise: the lifter's own liking of it.
  final double Function(String exerciseId)? appeal;

  /// Exercises never to pick.
  final Set<String> excluded;

  /// Working sets an exercise gets when the time allows, and at most.
  final int defaultSets;
  final int maxSets;

  /// Time kept free for something after the lifting, in seconds.
  final int reservedSeconds;

  /// Exercises planned before sets are added; by default
  /// [exerciseCountFor] the time.
  final int? exerciseCount;

  /// Exercises at most, however much time is left; by default as many
  /// as fit.
  final int? maxExercises;
}

/// A workout for today.
///
/// The focus says which muscles and movements are wanted, in order of
/// importance; a muscle that is still recovering moves down that order.
/// For each one an exercise is chosen that the gym allows: a staple the
/// lifter knows rather than an oddity, with the seed deciding among good
/// ones. Exercises are added, then sets, for as long as they fit the
/// time. Big lifts come first, the first of them with warm-up sets.
GeneratedWorkout generateWorkout(GeneratorRequest request) {
  double freshnessOf(String muscle) =>
      request.recovery?.freshnessOf(muscle) ?? 1;
  final ownNeeds = request.needs;
  final focus = switch (request.focus) {
    WorkoutFocus.auto when ownNeeds != null => WorkoutFocus.fullBody,
    WorkoutFocus.auto => freshestFocus(freshnessOf),
    final asked => asked,
  };
  final build = _Build(request, freshnessOf);
  final needs = _byWeight(ownNeeds ?? focusNeeds[focus]!, freshnessOf);
  // Enough exercises for the time first, each at its fewest sets; then
  // sets; then, where the gym left a need unmet, more exercises.
  build
    ..addExercises(
      needs,
      upTo: request.exerciseCount ?? exerciseCountFor(request.minutes),
    )
    ..addSets(upTo: request.defaultSets)
    ..addExercises(needs, upTo: request.maxExercises)
    ..addSets(upTo: request.defaultSets)
    ..addSets(upTo: request.maxSets);
  if (build.chosen.isEmpty) build.addExercises(needs, whateverTheTime: true);
  final chosen = [
    ...build.chosen.where((c) => c.isCompound),
    ...build.chosen.where((c) => !c.isCompound),
  ];
  return GeneratedWorkout(
    focus: focus,
    routine: Routine(
      id: request.routineId,
      name: '',
      slots: [
        for (final (index, c) in chosen.indexed)
          buildSlot(
            's${index + 1}',
            c.exercise,
            warmups: c.warmups,
            working: c.working,
            withRir: request.withRir,
            workingSet: request.workingSet,
          ),
      ],
    ),
    picks: [
      for (final c in chosen)
        GeneratedPick(exercise: c.exercise, muscle: c.muscle),
    ],
  );
}

/// How many exercises a workout of [minutes] is planned with: one per
/// ten minutes, at least two.
int exerciseCountFor(int minutes) => math.max(2, (minutes / 10).round());

/// The needs of a focus with the fresher and more important first: a
/// need loses up to two thirds of its weight as its muscle tires.
List<FocusNeed> _byWeight(
  List<FocusNeed> needs,
  double Function(String muscle) freshnessOf,
) {
  final weighted =
      [
        for (final (index, need) in needs.indexed)
          (
            (needs.length - index) /
                needs.length *
                (0.35 + 0.65 * need.muscles.map(freshnessOf).reduce(math.max)),
            index,
            need,
          ),
      ]..sort((a, b) {
        final byWeight = b.$1.compareTo(a.$1);
        return byWeight != 0 ? byWeight : a.$2.compareTo(b.$2);
      });
  return [for (final (_, _, need) in weighted) need];
}

class _Chosen {
  _Chosen(this.candidate, this.muscle, this.warmups, this.working);

  final _Candidate candidate;
  final String muscle;
  final int warmups;
  int working;

  Exercise get exercise => candidate.exercise;
  bool get isCompound => candidate.family.isCompound;
}

/// An exercise that could be chosen, with what choosing looks at.
class _Candidate {
  _Candidate(this.exercise)
    : family = movementOf(exercise),
      equipmentClass = equipmentClassOf(exercise),
      staple = stapleScore(exercise);

  final Exercise exercise;
  final MovementFamily family;
  final EquipmentClass? equipmentClass;
  final double staple;
}

/// A workout while it is put together.
class _Build {
  _Build(this.request, this.freshnessOf)
    : _random = math.Random(request.seed),
      _left = request.minutes * 60 - request.reservedSeconds {
    final known = browsableExercises(
      request.exercises,
      used: request.use.keys.toSet(),
    );
    _pool = [
      for (final exercise in known)
        if (!request.excluded.contains(exercise.id) &&
            isStrengthExercise(exercise) &&
            exercise.primaryMuscles.isNotEmpty &&
            (request.gym == null ||
                (gymFitOf(exercise, request.gym) == GymFit.possible &&
                    hasKettlebellsFor(exercise, request.gym!))))
          _Candidate(exercise),
    ]..sort((a, b) => a.exercise.id.compareTo(b.exercise.id));
  }

  final GeneratorRequest request;
  final double Function(String muscle) freshnessOf;
  final math.Random _random;
  late final List<_Candidate> _pool;
  final chosen = <_Chosen>[];
  final _tried = <FocusNeed>{};
  int _left;

  /// Goes through [needs] once and adds an exercise for each that still
  /// fits the time at its fewest sets, until there are [upTo] of them.
  void addExercises(
    List<FocusNeed> needs, {
    int? upTo,
    bool whateverTheTime = false,
  }) {
    // Needs no exercise was found or tried for yet come first, so a
    // second round starts where the first one stopped.
    final ordered = [
      ...needs.where((need) => !_tried.contains(need)),
      ...needs.where(_tried.contains),
    ];
    for (final need in ordered) {
      if (upTo != null && chosen.length >= upTo) return;
      if (!whateverTheTime && _left < _cheapestSlotSeconds) return;
      _tried.add(need);
      final muscle = _freshest(need.muscles);
      final picked = _pick(muscle, need);
      if (picked == null) continue;
      for (final warmups in {_warmupsFor(picked, muscle), 0}) {
        final cost = _costOf(picked.exercise, warmups, minWorkingSets);
        if (cost > _left && !(whateverTheTime && warmups == 0)) continue;
        chosen.add(_Chosen(picked, muscle, warmups, minWorkingSets));
        _left -= cost;
        break;
      }
      if (whateverTheTime && chosen.isNotEmpty) return;
    }
  }

  /// Warm-up sets come before big lifts only: two before the first of a
  /// workout that has the time, one before the first for another part of
  /// the body.
  int _warmupsFor(_Candidate picked, String muscle) {
    if (!picked.family.isCompound) return 0;
    final isLong = request.minutes >= 45;
    if (!chosen.any((c) => c.isCompound)) return isLong ? 2 : 1;
    return isLong && !_isWarm(muscle) ? 1 : 0;
  }

  /// Spends what time is left on one more set per exercise, the big
  /// lifts first, round after round until every exercise has [upTo] sets
  /// or nothing more fits.
  void addSets({required int upTo}) {
    var added = true;
    while (added) {
      added = false;
      for (final c in [
        ...chosen.where((c) => c.isCompound),
        ...chosen.where((c) => !c.isCompound),
      ]) {
        if (c.working >= upTo) continue;
        final cost =
            _costOf(c.exercise, c.warmups, c.working + 1) -
            _costOf(c.exercise, c.warmups, c.working);
        if (cost > _left) continue;
        c.working++;
        _left -= cost;
        added = true;
      }
    }
  }

  int _costOf(Exercise exercise, int warmups, int working) =>
      estimateSlotSeconds(
        buildSlot(
          '',
          exercise,
          warmups: warmups,
          working: working,
          withRir: false,
          workingSet: request.workingSet,
        ),
      );

  static const _stapleEnough = 1.2;

  /// What six sessions of an exercise add to its score: enough to put a
  /// plain exercise the lifter trains on a par with a staple.
  static const _knownBonus = 0.8;

  /// The fastest slot there is: two brisk sets.
  static const _cheapestSlotSeconds = 270;

  bool _isWarm(String muscle) => chosen.any(
    (c) => c.isCompound && muscleRegionOf(c.muscle) == muscleRegionOf(muscle),
  );

  String _freshest(List<String> muscles) {
    var best = muscles.first;
    for (final muscle in muscles.skip(1)) {
      if (freshnessOf(muscle) > freshnessOf(best) + 0.1) best = muscle;
    }
    return best;
  }

  /// The best exercise for [muscle] that is not in the workout yet: of
  /// the wanted movement if there is one, else of any. `null` when the
  /// gym has nothing for the muscle.
  _Candidate? _pick(String muscle, FocusNeed need) {
    final taken = {for (final c in chosen) c.exercise.id};
    final forMuscle = [
      for (final candidate in _pool)
        if (!taken.contains(candidate.exercise.id) &&
            candidate.exercise.primaryMuscles.any(
              (m) => muscleMatches(muscle, m) || muscleMatches(m, muscle),
            ))
          candidate,
    ];
    final wanted = forMuscle
        .where((c) => need.families.contains(c.family))
        .toList();
    // Where the gym has only oddities of the wanted movement, a staple
    // of a like one serves the muscle better.
    final alike = wanted.any((c) => c.staple >= _stapleEnough)
        ? wanted
        : [
            ...wanted,
            ...forMuscle.where(
              (c) =>
                  c.staple >= _stapleEnough &&
                  c.family.isCompound == need.isCompound,
            ),
          ];
    final candidates = alike.isNotEmpty ? alike : forMuscle;
    _Candidate? best;
    var bestScore = double.negativeInfinity;
    for (final candidate in candidates) {
      final score = _scoreOf(candidate, muscle);
      if (score > bestScore) {
        best = candidate;
        bestScore = score;
      }
    }
    return best;
  }

  /// A staple the lifter knows scores highest; the seed moves every
  /// score a little, so that a shuffle brings other good exercises up.
  double _scoreOf(_Candidate candidate, String muscle) {
    final sessions = request.use[candidate.exercise.id]?.sessions ?? 0;
    final repeats = chosen.any(
      (c) =>
          c.candidate.family == candidate.family &&
          c.candidate.equipmentClass == candidate.equipmentClass,
    );
    return candidate.staple +
        (request.appeal?.call(candidate.exercise.id) ?? 0) +
        math.min(sessions, 6) / 6 * _knownBonus +
        _random.nextDouble() * 0.3 -
        (repeats ? 0.35 : 0);
  }
}
