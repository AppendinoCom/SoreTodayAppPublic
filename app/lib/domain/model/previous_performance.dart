import 'week_kind.dart';
import 'workout.dart';

/// What a lifter did the last time they trained an exercise.
class PreviousPerformance {
  const PreviousPerformance({
    required this.at,
    required this.sets,
    this.position,
    this.weekKind = WeekKind.normal,
    this.madeLighter = false,
  });

  /// Start of the workout it comes from.
  final DateTime at;
  final ProgramPosition? position;
  final List<LoggedSet> sets;

  /// The kind of program week it was done in: what an intro or a deload
  /// week logs is not judged as progress.
  final WeekKind weekKind;

  /// Done made lighter for the day's Readiness (the workout's mark is
  /// `lighter`, docs/wellness/READINESS_PLAN.md §11.4.3): like an easy
  /// week, neither progress nor a miss.
  final bool madeLighter;

  /// Not a normal session to judge progress by: an intro or a deload
  /// week, or a session made lighter for Readiness.
  bool get isEasy => weekKind.isEasy || madeLighter;
}
