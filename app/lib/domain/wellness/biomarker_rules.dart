/// The numbers behind the biomarker tiles and trend pages
/// (docs/WELLNESS.md part 8). Starting values, named so they can be tuned
/// without touching the logic.
abstract final class BiomarkerRules {
  /// The days the tile's average is taken over, the day looked at
  /// included.
  static const averageDays = 7;

  /// Time asleep is marked only under this share of sleep needed.
  static const sleepMarkedUnder = 0.9;

  /// The top of the band drawn for time asleep, as a share of sleep
  /// needed. Only the bottom marks anything.
  static const sleepBandTop = 1.25;

  /// Ranges up to this many days draw one mark a day; longer ones one bar
  /// a week.
  static const dailyMarksUpTo = 30;

  /// The days of one bar on the longer ranges.
  static const weekDays = 7;
}
