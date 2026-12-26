import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/check_in.dart';
import '../../../domain/wellness/check_in_rules.dart';

/// The answers in the check-in sheet while the lifter gives them. No
/// Flutter: the sheet shows it and asks it whether it can be saved.
class CheckInDraft {
  const CheckInDraft({
    required this.day,
    this.soreness,
    this.rested,
    this.stress,
    this.bedtime,
    this.wakeTime,
    this.sleepQuality,
    this.restingHr = '',
    this.hrv = '',
  });

  /// The answers of [checkIn], to change.
  factory CheckInDraft.of(CheckIn checkIn) => CheckInDraft(
    day: checkIn.day,
    soreness: checkIn.soreness,
    rested: checkIn.rested,
    stress: checkIn.stress,
    bedtime: checkIn.bedtime,
    wakeTime: checkIn.wakeTime,
    sleepQuality: checkIn.sleepQuality,
    restingHr: checkIn.restingHr?.toString() ?? '',
    hrv: _number(checkIn.hrv),
  );

  final CalendarDay day;
  final int? soreness;
  final int? rested;
  final int? stress;
  final ClockTime? bedtime;
  final ClockTime? wakeTime;
  final int? sleepQuality;

  /// The typed values as typed; empty for none.
  final String restingHr;
  final String hrv;

  static String _number(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.round().toString()
        : value.toString();
  }

  /// The three answers that make a check-in are given.
  bool get answered => soreness != null && rested != null && stress != null;

  /// The night as far as it is given, in minutes; `null` without both
  /// times.
  int? get nightLength => bedtime != null && wakeTime != null
      ? nightMinutes(bedtime!, wakeTime!)
      : null;

  /// The typed resting heart rate: `null` for none, and for text that is
  /// not a whole number (see [typedValid]).
  int? get _hr => int.tryParse(restingHr.trim());
  double? get _hrv => double.tryParse(hrv.trim().replaceAll(',', '.'));

  /// Whether what is typed reads as numbers.
  bool get typedValid =>
      (restingHr.trim().isEmpty || _hr != null) &&
      (hrv.trim().isEmpty || _hrv != null);

  /// The check-in it makes, answered at [at]; `null` until the three
  /// answers are given.
  CheckIn? toCheckIn(DateTime at) {
    if (!answered) return null;
    return CheckIn(
      day: day,
      soreness: soreness!,
      rested: rested!,
      stress: stress!,
      answeredAt: at,
      bedtime: bedtime,
      wakeTime: wakeTime,
      sleepQuality: sleepQuality,
      restingHr: _hr,
      hrv: _hrv,
    );
  }

  /// What keeps it from being saved; empty when it can be.
  List<CheckInProblem> problems(DateTime at) {
    final checkIn = toCheckIn(at);
    if (checkIn == null) return const [CheckInProblem.answerOutOfRange];
    return checkInProblems(checkIn);
  }

  /// Whether *Save* is active.
  bool canSave(DateTime at) => typedValid && problems(at).isEmpty;

  CheckInDraft copyWith({
    int? soreness,
    int? rested,
    int? stress,
    ClockTime? bedtime,
    ClockTime? wakeTime,
    int? sleepQuality,
    String? restingHr,
    String? hrv,
  }) => CheckInDraft(
    day: day,
    soreness: soreness ?? this.soreness,
    rested: rested ?? this.rested,
    stress: stress ?? this.stress,
    bedtime: bedtime ?? this.bedtime,
    wakeTime: wakeTime ?? this.wakeTime,
    sleepQuality: sleepQuality ?? this.sleepQuality,
    restingHr: restingHr ?? this.restingHr,
    hrv: hrv ?? this.hrv,
  );

  /// The same without the night (bedtime, wake time and quality).
  CheckInDraft withoutNight() => CheckInDraft(
    day: day,
    soreness: soreness,
    rested: rested,
    stress: stress,
    restingHr: restingHr,
    hrv: hrv,
  );
}
