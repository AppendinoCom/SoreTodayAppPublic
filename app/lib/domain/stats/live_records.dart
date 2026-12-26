import '../model/workout.dart';
import '../model/planned_set.dart';

/// A set that lifted heavier than ever, while the workout is on.
class LiveRecord {
  const LiveRecord({required this.exerciseId, required this.set});

  final String exerciseId;
  final LoggedSet set;
}

/// What tells one logged set from the others of a workout.
String liveRecordKey(String exerciseId, String? slotId, LoggedSet set) =>
    '$exerciseId|${slotId ?? ''}|${set.type.name}|${set.index}';

/// The sets of [workout] that are a weight record, by [liveRecordKey]. The
/// rule of the summary after the workout (`WorkoutSummary`): a work set
/// with reps heavier than anything in [bestBefore] (the heaviest weight of
/// each exercise in earlier workouts). An exercise done for the first time
/// sets none. Within the workout a set counts only when it is heavier than
/// the sets before it, so the medal sits on each new best, not on a set
/// that merely matched it.
Map<String, LiveRecord> liveRecords(
  Workout workout,
  Map<String, num> bestBefore,
) {
  final lifted = <({String exerciseId, String? slotId, LoggedSet set})>[
    for (final exercise in workout.exercises)
      for (final set in exercise.sets)
        if (set.type != SetType.warmup &&
            (set.reps ?? 0) > 0 &&
            set.weight != null)
          (exerciseId: exercise.exerciseId, slotId: exercise.slotId, set: set),
  ]..sort((a, b) => a.set.loggedAt.compareTo(b.set.loggedAt));
  final heaviest = <String, num>{...bestBefore};
  final records = <String, LiveRecord>{};
  for (final (:exerciseId, :slotId, :set) in lifted) {
    final best = heaviest[exerciseId];
    if (best == null) continue;
    if (set.weight! > best) {
      heaviest[exerciseId] = set.weight!;
      records[liveRecordKey(exerciseId, slotId, set)] = LiveRecord(
        exerciseId: exerciseId,
        set: set,
      );
    }
  }
  return records;
}
