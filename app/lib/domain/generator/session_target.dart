import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/workout.dart';
import '../profile/training_profile.dart';
import '../recovery/recovery.dart';
import '../stats/muscle_volume.dart';
import '../stats/volume_period.dart';
import 'workout_focus.dart';

/// What the lifter wants to train today.
sealed class SessionChoice {
  const SessionChoice();
}

/// "What should I train today": the app decides from the split, recovery
/// and the week so far.
class AutoSession extends SessionChoice {
  const AutoSession();
}

/// One day of a split, or the whole body.
class SplitSession extends SessionChoice {
  const SplitSession(this.focus) : assert(focus != WorkoutFocus.auto);

  final WorkoutFocus focus;
}

/// Muscles the lifter picked by hand, most important first.
class MuscleSession extends SessionChoice {
  const MuscleSession(this.muscles);

  final List<String> muscles;
}

/// A muscle the session trains and why: how fresh it is and how much it
/// got this week against what the goal asks.
class TargetMuscle {
  const TargetMuscle({
    required this.muscle,
    required this.freshness,
    required this.weeklySets,
    required this.weeklyTarget,
    this.lastTrainedAt,
  });

  final String muscle;

  /// From 0 to 1.
  final double freshness;

  /// Hard sets in the last seven days.
  final double weeklySets;
  final int weeklyTarget;
  final DateTime? lastTrainedAt;

  int get percent => (freshness * 100).round();
}

/// What a session is about: the needs to fill, in order, and the muscles
/// it targets with the reasons.
class SessionTarget {
  const SessionTarget({
    required this.focus,
    required this.needs,
    required this.targets,
  });

  /// The split day; `null` for hand-picked muscles.
  final WorkoutFocus? focus;
  final List<FocusNeed> needs;
  final List<TargetMuscle> targets;
}

/// Sets each muscle got in the seven days up to [now].
Map<String, double> weeklySetsOf(
  Iterable<Workout> workouts,
  Map<String, Exercise> exercises,
  DateTime now,
) {
  final period = VolumePeriod(
    now.subtract(const Duration(days: 6)),
    now.add(const Duration(days: 1)),
  );
  return muscleVolumeOf(VolumeIndex.of(workouts), exercises, period).sets;
}

/// The split days the lifter's split rotates through.
List<WorkoutFocus> splitDays(SplitPreference split) => switch (split) {
  SplitPreference.fullBody ||
  SplitPreference.auto => const [WorkoutFocus.fullBody],
  SplitPreference.upperLower => const [WorkoutFocus.upper, WorkoutFocus.lower],
  SplitPreference.pushPullLegs => const [
    WorkoutFocus.push,
    WorkoutFocus.pull,
    WorkoutFocus.legs,
  ],
};

/// How many of a day's needs count when it is judged.
const _judged = 5;

/// What to train today.
///
/// For [AutoSession] each day of the profile's split is scored by how
/// fresh its main muscles are and how far behind their weekly sets are;
/// the best day wins, the earlier of equals. A split day is taken as
/// asked; hand-picked muscles get a big lift and a small one each.
SessionTarget targetSession({
  required SessionChoice choice,
  required TrainingProfile profile,
  required RecoveryState recovery,
  required Map<String, double> weeklySets,
  required int weeklyTarget,
}) {
  double deficitOf(String muscle) {
    final done = weeklySets[canonicalMuscle(muscle)] ?? 0;
    final gap = 1 - done / weeklyTarget;
    return gap < 0 ? 0 : gap;
  }

  final (focus, needs) = switch (choice) {
    AutoSession() => _bestDay(profile, recovery.freshnessOf, deficitOf),
    SplitSession(:final focus) => (focus, focusNeeds[focus]!),
    MuscleSession(:final muscles) => (null, needsForMuscles(muscles)),
  };
  final seen = <String>{};
  final targets = <TargetMuscle>[];
  for (final need in needs) {
    final muscle = need.muscles.first;
    if (!seen.add(canonicalMuscle(muscle))) continue;
    targets.add(
      TargetMuscle(
        muscle: muscle,
        freshness: recovery.freshnessOf(muscle),
        weeklySets: weeklySets[canonicalMuscle(muscle)] ?? 0,
        weeklyTarget: weeklyTarget,
        lastTrainedAt: recovery.of(muscle)?.lastTrainedAt,
      ),
    );
  }
  return SessionTarget(focus: focus, needs: needs, targets: targets);
}

(WorkoutFocus, List<FocusNeed>) _bestDay(
  TrainingProfile profile,
  double Function(String) freshnessOf,
  double Function(String) deficitOf,
) {
  WorkoutFocus? best;
  var bestScore = double.negativeInfinity;
  for (final day in splitDays(profile.resolvedSplit)) {
    final needs = focusNeeds[day]!.take(_judged);
    final deficit =
        needs
            .map((need) => deficitOf(need.muscles.first))
            .reduce((a, b) => a + b) /
        needs.length;
    final score = 0.6 * focusFreshness(day, freshnessOf) + 0.4 * deficit;
    if (score > bestScore + 0.02) {
      best = day;
      bestScore = score;
    }
  }
  return (best!, focusNeeds[best]!);
}

/// The needs that train [muscles]: for each muscle the big lift the focus
/// tables know for it, then a small one; muscles in turn, so that with
/// little time each still gets its big lift first.
List<FocusNeed> needsForMuscles(List<String> muscles) {
  final perMuscle = [
    for (final muscle in muscles) _needsOf(canonicalMuscle(muscle)),
  ];
  final needs = <FocusNeed>[];
  for (var round = 0; perMuscle.any((list) => round < list.length); round++) {
    for (final list in perMuscle) {
      if (round < list.length) needs.add(list[round]);
    }
  }
  return needs;
}

List<FocusNeed> _needsOf(String muscle) {
  final known = <FocusNeed>[];
  for (final needs in focusNeeds.values) {
    for (final need in needs) {
      if (canonicalMuscle(need.muscles.first) != muscle) continue;
      if (known.any((k) => _sameFamilies(k, need))) continue;
      known.add(need);
    }
  }
  final compound = known.where((need) => need.isCompound).firstOrNull;
  final isolation = known.where((need) => !need.isCompound).firstOrNull;
  return [
    ?compound,
    isolation ?? FocusNeed([muscle], const {}),
    // A third, of any movement, for a lifter who picked one muscle and has
    // the time.
    FocusNeed([muscle], const {}),
  ];
}

bool _sameFamilies(FocusNeed a, FocusNeed b) =>
    a.families.length == b.families.length &&
    a.families.containsAll(b.families);
