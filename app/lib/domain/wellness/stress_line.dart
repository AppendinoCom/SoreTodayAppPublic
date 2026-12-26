import '../week_plan/calendar_day.dart';
import 'check_in.dart';

/// The stress answers of the check-ins over the last days
/// (docs/WELLNESS.md §7.1): only what was answered, nothing derived. A
/// day without a check-in is a gap.
class StressLine {
  const StressLine({required this.end, required this.answers});

  /// The days the line covers.
  static const days = 14;

  /// The last day of the line.
  final CalendarDay end;

  /// One answer (1 … 5) a day, oldest first, `null` for a day without a
  /// check-in; [days] long.
  final List<int?> answers;

  /// The first day of the line.
  CalendarDay get start => end.addDays(1 - answers.length);

  /// How many days have an answer.
  int get answered => answers.whereType<int>().length;

  /// The mean of the answers; `null` without any.
  double? get average {
    final given = answers.whereType<int>().toList();
    if (given.isEmpty) return null;
    return given.fold<int>(0, (sum, a) => sum + a) / given.length;
  }
}

/// The stress line of the [StressLine.days] days that end on [end], from
/// the check-ins by day.
StressLine stressLineOf(Map<CalendarDay, CheckIn> checkIns, CalendarDay end) =>
    StressLine(
      end: end,
      answers: [
        for (var back = StressLine.days - 1; back >= 0; back--)
          checkIns[end.addDays(-back)]?.stress,
      ],
    );
