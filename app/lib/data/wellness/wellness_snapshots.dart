import '../../domain/week_plan/calendar_day.dart';
import '../../domain/wellness/score_snapshot.dart';
import 'wellness_repository.dart';

/// Days up to today every one of which carries its numbers, data or not:
/// the longest range the trends show, 6 months.
const snapshotDays = 182;

/// Keeps the score snapshots (docs/WELLNESS.md 1.7): the numbers this
/// device works out, written into each day's document so the server can
/// answer without the formulas.
class WellnessSnapshots {
  WellnessSnapshots(this._days, {required this.clock});

  final WellnessRepository _days;
  final DateTime Function() clock;

  /// Writes the numbers of the days up to [today], at most [snapshotDays]
  /// of them and none before the first one there is anything of. With
  /// [since] only from that day on: nothing before it changed. Without, an
  /// older stored day whose snapshot is from older formulas is redone too.
  /// Only what changed is written; returns how many days were.
  Future<int> refresh(
    SnapshotInputs inputs, {
    required CalendarDay today,
    CalendarDay? since,
  }) async {
    final stored = await _days.snapshots();
    var written = 0;
    for (final day in _due(inputs, today, since, stored)) {
      // The app gets to breathe after each day: a pass over the whole range
      // never holds a frame up.
      await Future<void>.delayed(Duration.zero);
      final scores = scoreSnapshotOf(inputs, day);
      if (sameSnapshot(stored[day], scores)) continue;
      await _days.writeSnapshot(day, scores, clock());
      written++;
    }
    return written;
  }

  /// The days to look at, today first.
  List<CalendarDay> _due(
    SnapshotInputs inputs,
    CalendarDay today,
    CalendarDay? since,
    Map<CalendarDay, Object?> stored,
  ) {
    var from = today.addDays(1 - snapshotDays);
    final first = inputs.firstDay;
    for (final bound in [first, since]) {
      if (bound != null && from.isBefore(bound)) from = bound;
    }
    return [
      if (first != null)
        for (var day = today; !day.isBefore(from); day = day.addDays(-1)) day,
      if (since == null)
        for (final MapEntry(key: day, value: scores) in stored.entries)
          if ((first == null || day.isBefore(from)) &&
              isOutdatedSnapshot(scores))
            day,
    ];
  }
}
