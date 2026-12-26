import '../week_plan/calendar_day.dart';
import 'wellness_json.dart';

/// A time of the day on the wall clock, without a date: the bedtime and
/// the wake time of a night logged by hand.
class ClockTime implements Comparable<ClockTime> {
  const ClockTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The time written as `23:05`; `null` for anything else.
  static ClockTime? tryParse(Object? text) {
    if (text is! String) return null;
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(text);
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return ClockTime(hour, minute);
  }

  final int hour;
  final int minute;

  /// Minutes since midnight.
  int get minutes => hour * 60 + minute;

  String toText() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(ClockTime other) => minutes.compareTo(other.minutes);

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.minutes == minutes;

  @override
  int get hashCode => minutes;

  @override
  String toString() => toText();
}

/// The minutes from [bedtime] to [wake], across midnight when the wake
/// time is earlier on the clock: 23:00 to 06:00 is 420. The same time
/// twice is 0.
int nightMinutes(ClockTime bedtime, ClockTime wake) =>
    (wake.minutes - bedtime.minutes) % (24 * 60);

/// The morning check-in of one day (docs/WELLNESS.md §6): how the body
/// feels, and for a night the health store does not have, when the lifter
/// slept and how well. Health data: it never goes to a log.
class CheckIn {
  const CheckIn({
    required this.day,
    required this.soreness,
    required this.rested,
    required this.stress,
    required this.answeredAt,
    this.bedtime,
    this.wakeTime,
    this.sleepQuality,
    this.restingHr,
    this.hrv,
  });

  /// Reads a stored check-in of [day]; `null` when one of the three
  /// answers is missing. Every other field may be missing.
  static CheckIn? fromJson(CalendarDay day, Map<String, Object?> json) {
    final soreness = jsonInt(json['soreness']);
    final rested = jsonInt(json['rested']);
    final stress = jsonInt(json['stress']);
    final answeredAt = jsonMoment(json['answeredAt']);
    if (soreness == null || rested == null || stress == null) return null;
    if (answeredAt == null) return null;
    return CheckIn(
      day: day,
      soreness: soreness,
      rested: rested,
      stress: stress,
      answeredAt: answeredAt,
      bedtime: ClockTime.tryParse(json['bedtime']),
      wakeTime: ClockTime.tryParse(json['wakeTime']),
      sleepQuality: jsonInt(json['sleepQuality']),
      restingHr: jsonInt(json['restingHr']),
      hrv: jsonDouble(json['hrv']),
    );
  }

  /// The day the lifter woke up on.
  final CalendarDay day;

  /// 1 (none) … 5 (very sore).
  final int soreness;

  /// How rested the lifter feels: 1 (drained) … 5 (fresh).
  final int rested;

  /// 1 (calm) … 5 (very stressed).
  final int stress;

  /// When it was last saved.
  final DateTime answeredAt;

  /// The night before [day], asked only when the health store has none.
  final ClockTime? bedtime;
  final ClockTime? wakeTime;

  /// 1 (poor) … 5 (great), with the two times.
  final int? sleepQuality;

  /// Typed by the lifter, in bpm.
  final int? restingHr;

  /// Typed by the lifter, in ms.
  final double? hrv;

  /// Whether the lifter logged the night (both times).
  bool get hasNight => bedtime != null && wakeTime != null;

  /// Minutes from bedtime to wake time; `null` without a logged night.
  int? get nightLength => hasNight ? nightMinutes(bedtime!, wakeTime!) : null;

  CheckIn copyWith({DateTime? answeredAt}) => CheckIn(
    day: day,
    soreness: soreness,
    rested: rested,
    stress: stress,
    answeredAt: answeredAt ?? this.answeredAt,
    bedtime: bedtime,
    wakeTime: wakeTime,
    sleepQuality: sleepQuality,
    restingHr: restingHr,
    hrv: hrv,
  );

  /// The stored document, camelCase, without the day (it is the row's id).
  Map<String, Object?> toJson() => {
    'soreness': soreness,
    'rested': rested,
    'stress': stress,
    if (bedtime != null) 'bedtime': bedtime!.toText(),
    if (wakeTime != null) 'wakeTime': wakeTime!.toText(),
    if (sleepQuality != null) 'sleepQuality': sleepQuality,
    if (restingHr != null) 'restingHr': restingHr,
    if (hrv != null) 'hrv': rounded(hrv, 1),
    'answeredAt': answeredAt.toUtc().toIso8601String(),
  };
}
