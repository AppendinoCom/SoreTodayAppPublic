import '../rest/rest_timer.dart';

/// The rest the workout's Live Activity counts down: the lock screen and
/// the Dynamic Island show it until [endsAt], counting by themselves
/// (ios/Runner/Watch/LiveActivityController.swift). The phone sends a new
/// one whenever the rest starts, is made longer or shorter, or stops.
class LockScreenRest {
  const LockScreenRest({required this.workoutId, required this.endsAt});

  /// The workout the rest belongs to; the activity of any other workout
  /// shows no rest.
  final String workoutId;
  final DateTime endsAt;

  /// The end travels as milliseconds since 1970, exact on both sides.
  Map<String, Object?> toJson() => {
    'workoutId': workoutId,
    'endsAt': endsAt.millisecondsSinceEpoch,
  };

  @override
  bool operator ==(Object other) =>
      other is LockScreenRest &&
      other.workoutId == workoutId &&
      other.endsAt == endsAt;

  @override
  int get hashCode => Object.hash(workoutId, endsAt);

  @override
  String toString() => 'LockScreenRest($workoutId until $endsAt)';
}

/// The rest the lock screen shows at [now] while [timer] runs: none when
/// no rest runs, it is over, or it was started outside a workout.
LockScreenRest? lockScreenRestOf(RestTimer? timer, {required DateTime now}) {
  final workoutId = timer?.workoutId;
  if (timer == null || workoutId == null || timer.isOver(now)) return null;
  return LockScreenRest(workoutId: workoutId, endsAt: timer.endsAt);
}
