import 'check_in.dart';

/// The checks of the morning check-in before it is saved
/// (docs/WELLNESS.md §6.2). Every limit is a named constant here.
abstract final class CheckInRules {
  /// Each answer is one of five keys.
  static const lowestAnswer = 1;
  static const highestAnswer = 5;

  /// A logged night shorter than this, or longer than [longNightMinutes],
  /// asks *Is that right?* before it is saved.
  static const shortNightMinutes = 60;
  static const longNightMinutes = 14 * 60;

  /// Typed resting heart rate, bpm.
  static const lowestRestingHr = 30;
  static const highestRestingHr = 130;

  /// Typed HRV, ms.
  static const lowestHrv = 5;
  static const highestHrv = 250;
}

/// What keeps a check-in from being saved.
enum CheckInProblem {
  /// An answer is not 1 … 5.
  answerOutOfRange,

  /// Only one of bedtime and wake time is given.
  nightIncomplete,

  /// Bedtime and wake time are the same time.
  nightEmpty,

  /// A sleep quality without the two times, or the times without it.
  qualityWithoutNight,

  /// The typed resting heart rate is outside 30 … 130 bpm.
  restingHrOutOfRange,

  /// The typed HRV is outside 5 … 250 ms.
  hrvOutOfRange,
}

bool _isAnswer(int? value) =>
    value == null ||
    (value >= CheckInRules.lowestAnswer && value <= CheckInRules.highestAnswer);

/// Every problem of [checkIn]; empty when it can be saved.
List<CheckInProblem> checkInProblems(CheckIn checkIn) {
  final night = checkIn.bedtime != null || checkIn.wakeTime != null;
  final hr = checkIn.restingHr;
  final hrv = checkIn.hrv;
  return [
    if (![
      checkIn.soreness,
      checkIn.rested,
      checkIn.stress,
      checkIn.sleepQuality,
    ].every(_isAnswer))
      CheckInProblem.answerOutOfRange,
    if (night && !checkIn.hasNight) CheckInProblem.nightIncomplete,
    if (checkIn.nightLength == 0) CheckInProblem.nightEmpty,
    if (checkIn.hasNight != (checkIn.sleepQuality != null))
      CheckInProblem.qualityWithoutNight,
    if (hr != null &&
        (hr < CheckInRules.lowestRestingHr ||
            hr > CheckInRules.highestRestingHr))
      CheckInProblem.restingHrOutOfRange,
    if (hrv != null &&
        (hrv < CheckInRules.lowestHrv || hrv > CheckInRules.highestHrv))
      CheckInProblem.hrvOutOfRange,
  ];
}

/// Whether the logged night of [checkIn] is so short or so long that the
/// lifter is asked *Is that right?* first. A check-in without a night
/// never asks.
bool nightNeedsConfirming(CheckIn checkIn) {
  final length = checkIn.nightLength;
  return length != null && nightLengthNeedsConfirming(length);
}

/// Whether a night of [minutes] (bedtime to wake time) asks first. A
/// night of 0 is refused instead (`CheckInProblem.nightEmpty`).
bool nightLengthNeedsConfirming(int minutes) =>
    minutes > 0 &&
    (minutes < CheckInRules.shortNightMinutes ||
        minutes > CheckInRules.longNightMinutes);
