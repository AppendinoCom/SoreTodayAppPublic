/// Where a day of a run stands.
enum DayStatus {
  /// Nothing to train on this day.
  rest,
  planned,

  /// The day the run offers to train now.
  upNext,

  /// A workout of the day is begun and not finished.
  inProgress,
  done,

  /// The lifter chose not to train it; it can still be trained anyway.
  skipped,
}
