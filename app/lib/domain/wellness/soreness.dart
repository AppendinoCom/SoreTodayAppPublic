import '../model/workout.dart';
import '../recovery/recovery.dart';
import '../recovery/recovery_summary.dart';

/// The most muscles the soreness line names (docs/WELLNESS.md §3.3).
const sorenessMuscles = 3;

/// The soreness line on Today: the muscles the recovery model holds as
/// recovering, most tired first, and how many of the latest workouts they
/// come from.
class Soreness {
  const Soreness({required this.muscles, required this.workouts});

  /// At most [sorenessMuscles], the most tired first.
  final List<MuscleRecovery> muscles;

  /// The latest workouts, back to the oldest that last trained one of
  /// [muscles].
  final int workouts;
}

/// The soreness of [state] from the log [workouts]; `null` when no
/// muscle is recovering.
Soreness? sorenessOf(RecoveryState state, Iterable<Workout> workouts) {
  final tired = tiredMuscles(state, limit: sorenessMuscles);
  if (tired.isEmpty) return null;
  final oldest = tired
      .map((m) => m.lastTrainedAt)
      .nonNulls
      .fold<DateTime?>(null, (a, b) => a == null || b.isBefore(a) ? b : a);
  final count = oldest == null
      ? 0
      : workouts
            .where(
              (w) =>
                  !w.startedAt.isBefore(oldest) &&
                  !w.startedAt.isAfter(state.at),
            )
            .length;
  return Soreness(muscles: tired, workouts: count);
}
