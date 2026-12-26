import '../settings/distance_unit.dart';
import 'cardio_modality.dart';

/// What a cardio session started freely runs towards.
enum SessionGoalKind {
  /// No target: the session runs until the lifter ends it.
  none,

  /// A time to reach, in seconds.
  time,

  /// A distance to cover, in metres.
  distance;

  static SessionGoalKind ofName(String? name) =>
      values.firstWhere((kind) => kind.name == name, orElse: () => none);
}

/// The goal of a session the lifter started on an activity of their own
/// choice: none, a time or a distance. It is data of the session (stored
/// on its plan), not a screen's state. Reaching it does not end the
/// session: the lifter may keep going.
class SessionGoal {
  const SessionGoal.open() : kind = SessionGoalKind.none, value = 0;

  const SessionGoal.time(int seconds)
    : kind = SessionGoalKind.time,
      value = seconds;

  const SessionGoal.distance(num meters)
    : kind = SessionGoalKind.distance,
      value = meters;

  /// Reads a stored goal; `null` for anything that is not one. A time or
  /// distance that is not positive reads as no goal.
  static SessionGoal? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = SessionGoalKind.ofName(json['kind'] as String?);
    final value = json['value'];
    final amount = value is num && value > 0 ? value : null;
    return switch (kind) {
      SessionGoalKind.time when amount != null => SessionGoal.time(
        amount.round(),
      ),
      SessionGoalKind.distance when amount != null => SessionGoal.distance(
        amount,
      ),
      _ => const SessionGoal.open(),
    };
  }

  final SessionGoalKind kind;

  /// Seconds for a time, metres for a distance, 0 without a goal.
  final num value;

  bool get isOpen => kind == SessionGoalKind.none;

  /// The target time in seconds, for a time goal.
  int? get seconds => kind == SessionGoalKind.time ? value.round() : null;

  /// The target distance in metres, for a distance goal.
  num? get meters => kind == SessionGoalKind.distance ? value : null;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    if (!isOpen) 'value': value,
  };

  @override
  bool operator ==(Object other) =>
      other is SessionGoal && other.kind == kind && other.value == value;

  @override
  int get hashCode => Object.hash(kind, value);

  @override
  String toString() => 'SessionGoal(${kind.name}, $value)';
}

/// How far a session is towards its goal.
class GoalProgress {
  const GoalProgress({required this.fraction, required this.left});

  /// Done over target: 0 at the start, 1 when reached, above 1 beyond.
  /// 0 for no goal, or a distance goal nothing measures.
  final double fraction;

  /// Seconds or metres still to go, never below 0; `null` for no goal or
  /// a distance nothing measures.
  final num? left;

  bool get isReached => fraction >= 1;
}

/// How far [goal] is after [seconds] of activity and [meters] measured
/// (`null` when nothing measures the distance, as on a machine without
/// GPS).
GoalProgress goalProgress(
  SessionGoal goal, {
  required int seconds,
  num? meters,
}) {
  final done = switch (goal.kind) {
    SessionGoalKind.none => null,
    SessionGoalKind.time => seconds,
    SessionGoalKind.distance => meters,
  };
  if (done == null || goal.value <= 0) {
    return const GoalProgress(fraction: 0, left: null);
  }
  final left = goal.value - done;
  return GoalProgress(fraction: done / goal.value, left: left < 0 ? 0 : left);
}

/// Whether [modality] can have a goal of [kind]: a distance only where
/// it covers one.
bool allowsGoal(CardioModality modality, SessionGoalKind kind) =>
    kind != SessionGoalKind.distance || modality.hasDistance;

/// The quick time goals, in minutes.
const timeGoalMinutes = [10, 20, 30, 45, 60];

/// Whether distances of [modality] are read and typed in metres whatever
/// the lifter's unit: a rower, a ski erg and a swim count in metres.
bool countsInMetres(CardioModality modality) =>
    modality == CardioModality.rowing ||
    modality == CardioModality.skiErg ||
    modality == CardioModality.swim;

/// The quick distance goals of [modality] in metres, in round numbers of
/// the lifter's [unit] (metres for a rower, ski erg or swim, which count
/// in metres whatever the unit). Empty where it covers no distance.
List<num> distanceGoalPresets(CardioModality modality, DistanceUnit unit) {
  if (!modality.hasDistance) return const [];
  if (countsInMetres(modality)) {
    return modality == CardioModality.swim
        ? const [400, 800, 1500, 2000]
        : const [1000, 2000, 5000, 10000];
  }
  final units = switch (modality) {
    CardioModality.outdoorRun || CardioModality.treadmill =>
      unit == DistanceUnit.km ? [3, 5, 10, 21.1] : [1, 3, 5, 13.1],
    CardioModality.walk || CardioModality.elliptical => [2, 3, 5, 8],
    CardioModality.hike => [5, 10, 15, 20],
    CardioModality.bike ||
    CardioModality.outdoorCycle ||
    CardioModality.airBike => [10, 20, 30, 50],
    _ => [1, 3, 5, 10],
  };
  return [for (final u in units) (u * unit.meters).round()];
}
