import '../model/planned_set.dart';
import '../model/slot.dart';
import 'watch_view.dart';

/// The plan of an exercise's working sets for the watch's detail page:
/// `3 × 8–10 · RIR 2`. Warm-ups never count, and the RIR is the plan's,
/// only where it sets one (docs/watch/protocol.md, `plan`).
class WatchPlan {
  const WatchPlan({
    required this.sets,
    this.repsMin,
    this.repsMax,
    this.repsText,
    this.seconds,
    this.rir,
    this.rirMax,
  });

  final int sets;

  /// The reps all working sets ask for; `null` when they differ.
  final int? repsMin;
  final int? repsMax;

  /// A count the plan names in words (`AMRAP`).
  final String? repsText;

  /// The time each working set asks for, for sets by time.
  final int? seconds;

  /// The lowest and, when it differs, highest RIR of the working sets.
  final num? rir;
  final num? rirMax;

  Map<String, Object?> toJson() => {
    'sets': sets,
    'repsMin': ?repsMin,
    'repsMax': ?repsMax,
    'repsText': ?repsText,
    'seconds': ?seconds,
    'rir': ?rir,
    'rirMax': ?rirMax,
  };
}

/// [slot]'s working sets at a glance; `null` without a plan or without
/// working sets.
WatchPlan? watchPlanOf(Slot? slot) {
  final working = [
    for (final set in slot?.sets ?? const <PlannedSet>[])
      if (set.type == SetType.working) set,
  ];
  if (working.isEmpty) return null;
  final reps = {for (final set in working) ?set.reps};
  final rep = reps.length == 1 ? reps.single : null;
  final times = {for (final set in working) ?(set.seconds ?? set.holdSeconds)};
  final rirs = [for (final set in working) ?set.rir]..sort();
  return WatchPlan(
    sets: working.length,
    repsMin: rep?.min,
    repsMax: rep?.max,
    repsText: rep?.text,
    seconds: times.length == 1 ? times.single : null,
    rir: rirs.firstOrNull,
    rirMax: rirs.length > 1 && rirs.last != rirs.first ? rirs.last : null,
  );
}

/// The workout so far for the watch's stats page: working sets only,
/// never warm-ups (docs/watch/protocol.md, `stats`).
class WatchStats {
  const WatchStats({
    required this.volumeKg,
    required this.setsDone,
    required this.setsTotal,
  });

  /// Kilograms × reps of the working sets logged.
  final double volumeKg;
  final int setsDone;

  /// Done plus the sets still open in exercises not skipped or completed.
  final int setsTotal;

  Map<String, Object?> toJson() => {
    'volumeKg': volumeKg,
    'setsDone': setsDone,
    'setsTotal': setsTotal,
  };
}

/// What [exercises] come to so far.
WatchStats watchStatsOf(List<WatchExercise> exercises) {
  var volume = 0.0;
  var done = 0;
  var open = 0;
  for (final exercise in exercises) {
    final isPassed = exercise.isSkipped || exercise.isCompleted;
    for (final set in exercise.sets) {
      if (set.type == SetType.warmup) continue;
      final logged = set.logged;
      if (logged != null) {
        done++;
        volume += ((logged.weight ?? 0) * (logged.reps ?? 0)).toDouble();
      } else if (!isPassed) {
        open++;
      }
    }
  }
  return WatchStats(
    volumeKg: (volume * 1000).roundToDouble() / 1000,
    setsDone: done,
    setsTotal: done + open,
  );
}
