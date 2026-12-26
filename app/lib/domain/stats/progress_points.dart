import 'package:collection/collection.dart';

import '../cardio/cardio.dart';
import '../settings/distance_unit.dart';
import 'exercise_sessions.dart';

/// One dot of a progress chart: a session and its value.
class ProgressPoint {
  const ProgressPoint(
    this.at,
    this.value,
    this.workoutId, {
    this.isEasyWeek = false,
  });

  final DateTime at;
  final double value;
  final String workoutId;

  /// From an intro or a deload week: marked, and not a step back.
  final bool isEasyWeek;
}

/// The points that say how progress goes: without intro and deload weeks,
/// unless there is nothing else.
List<ProgressPoint> judgedPoints(List<ProgressPoint> points) {
  final normal = [
    for (final point in points)
      if (!point.isEasyWeek) point,
  ];
  return normal.isEmpty ? points : normal;
}

/// Best estimated one-rep max of each session that has one.
List<ProgressPoint> oneRepMaxPoints(Iterable<ExerciseSession> sessions) => [
  for (final session in sessions)
    if (session.oneRepMax case final max?)
      ProgressPoint(
        session.at,
        max,
        session.workoutId,
        isEasyWeek: session.weekKind.isEasy,
      ),
];

/// Weight of the top set of each session that has one.
List<ProgressPoint> topSetPoints(Iterable<ExerciseSession> sessions) => [
  for (final session in sessions)
    if (session.topSet?.weight case final weight?)
      ProgressPoint(
        session.at,
        weight.toDouble(),
        session.workoutId,
        isEasyWeek: session.weekKind.isEasy,
      ),
];

/// Volume of each session that moved any weight.
List<ProgressPoint> volumePoints(Iterable<ExerciseSession> sessions) => [
  for (final session in sessions)
    if (session.volume > 0)
      ProgressPoint(
        session.at,
        session.volume,
        session.workoutId,
        isEasyWeek: session.weekKind.isEasy,
      ),
];

/// Distance covered in each session that has one, in metres.
List<ProgressPoint> distancePoints(Iterable<ExerciseSession> sessions) => [
  for (final session in sessions)
    if (CardioTotals.of(session.workSets).meters case final meters
        when meters > 0)
      ProgressPoint(
        session.at,
        meters.toDouble(),
        session.workoutId,
        isEasyWeek: session.weekKind.isEasy,
      ),
];

/// Time spent in each session done as cardio, in seconds.
List<ProgressPoint> durationPoints(Iterable<ExerciseSession> sessions) => [
  for (final session in sessions)
    if (CardioTotals.of(session.workSets).seconds case final seconds
        when seconds > 0)
      ProgressPoint(
        session.at,
        seconds.toDouble(),
        session.workoutId,
        isEasyWeek: session.weekKind.isEasy,
      ),
];

/// The fastest pace of each session with a time and a distance, in seconds
/// per one [unit].
List<ProgressPoint> pacePoints(
  Iterable<ExerciseSession> sessions,
  DistanceUnit unit,
) => [
  for (final session in sessions)
    if (session.workSets
            .map((set) => paceOf(set.seconds, set.meters, unit))
            .nonNulls
            .minOrNull
        case final pace?)
      ProgressPoint(
        session.at,
        pace,
        session.workoutId,
        isEasyWeek: session.weekKind.isEasy,
      ),
];
