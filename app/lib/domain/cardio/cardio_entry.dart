import '../model/planned_set.dart';
import '../model/workout.dart';
import 'cardio_metrics.dart';
import 'cardio_modality.dart';
import 'cardio_plan.dart';
import 'cardio_segment.dart';
import 'cardio_session.dart';

/// A cardio session the lifter logs after the fact on the Cardio screen:
/// what it was, when, how long, how far and what else they know of it.
class CardioEntry {
  const CardioEntry({
    required this.modality,
    required this.start,
    required this.seconds,
    this.meters,
    this.metrics,
    this.name,
  });

  final CardioModality modality;
  final DateTime start;
  final int seconds;

  /// What was covered; ignored for a modality without a distance.
  final num? meters;
  final CardioMetrics? metrics;

  /// What another activity was (`Tennis`); the workout's name.
  final String? name;

  /// The distance it is logged with: the one typed, else for a swim the
  /// pool's length times the lengths. A modality without a distance logs
  /// 0 m, as a machine without a counter does, so it still counts as
  /// cardio everywhere.
  num get loggedMeters {
    if (!modality.hasDistance) return 0;
    final typed = meters;
    if (typed != null && typed > 0) return typed;
    final metrics = this.metrics;
    return swumMeters(poolLength: metrics?.poolLength, laps: metrics?.laps) ??
        0;
  }
}

/// [entry] as a finished workout [id] called [name], with one logged set
/// of the exercise [exerciseId]. Its plan is one steady part at the
/// effort the lifter gave (4 without one), so the session reads as easy
/// or hard by that effort. [importedFrom] names the health store it came
/// from (`Workout.importedFrom`).
Workout cardioEntryWorkout(
  CardioEntry entry, {
  required String id,
  required String name,
  required String exerciseId,
  String? importedFrom,
}) {
  final end = entry.start.add(Duration(seconds: entry.seconds));
  final effort = entry.metrics?.effort ?? 4;
  final session = CardioSession(
    type: effort >= 7 ? CardioSessionType.tempo : CardioSessionType.easy,
    modality: entry.modality,
    segments: [
      CardioSegment(
        seconds: entry.seconds,
        target: CardioTarget(
          kind: effort >= 7 ? SegmentKind.work : SegmentKind.steady,
          effort: effort,
        ),
      ),
    ],
  );
  final plan = cardioRoutine(
    session,
    id: id,
    name: name,
    exerciseId: exerciseId,
  );
  final slot = plan.slots.single;
  return Workout(
    id: id,
    startedAt: entry.start,
    completedAt: end,
    plan: plan,
    name: name,
    importedFrom: importedFrom,
    exercises: [
      WorkoutExercise(
        exerciseId: exerciseId,
        slotId: slot.id,
        sets: [
          LoggedSet(
            type: SetType.working,
            index: 0,
            loggedAt: end,
            seconds: entry.seconds,
            meters: entry.loggedMeters,
            cardio: entry.metrics,
          ),
        ],
      ),
    ],
  );
}
