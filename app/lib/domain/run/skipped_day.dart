/// A training day of a run the lifter chose not to train (ADR 0007).
///
/// Kept on the run as a list, one entry per day and cycle, so the day reads
/// "Skipped" for good instead of "planned" behind the run. Training it
/// anyway takes the entry away.
class SkippedDay {
  const SkippedDay({
    required this.cycle,
    required this.weekNumber,
    required this.dayId,
    required this.skippedAt,
  });

  /// The synced form, `program_runs.skipped_days`; `null` for anything
  /// that is not a well-formed entry.
  static SkippedDay? fromJson(Object? json) {
    if (json is! Map) return null;
    final cycle = json['cycle'], week = json['week_number'];
    final day = json['day_id'], at = json['skipped_at'];
    if (cycle is! int || week is! int || day is! String || at is! String) {
      return null;
    }
    final skippedAt = DateTime.tryParse(at);
    if (skippedAt == null) return null;
    return SkippedDay(
      cycle: cycle,
      weekNumber: week,
      dayId: day,
      skippedAt: skippedAt,
    );
  }

  final int cycle;
  final int weekNumber;
  final String dayId;
  final DateTime skippedAt;

  bool isAt(int cycle, int weekNumber, String dayId) =>
      this.cycle == cycle &&
      this.weekNumber == weekNumber &&
      this.dayId == dayId;

  Map<String, Object?> toJson() => {
    'cycle': cycle,
    'week_number': weekNumber,
    'day_id': dayId,
    'skipped_at': skippedAt.toUtc().toIso8601String(),
  };
}

/// The entries of a synced `skipped_days` value; a malformed one is left out.
List<SkippedDay> skippedDaysOf(Object? json) => [
  if (json is List)
    for (final entry in json) ?SkippedDay.fromJson(entry),
];
