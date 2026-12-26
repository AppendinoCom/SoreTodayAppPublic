import '../health/wellness_samples.dart';
import '../week_plan/calendar_day.dart';
import 'night_sleep.dart';
import 'wellness_json.dart';

export '../health/wellness_samples.dart' show HrvKind, TemperatureKind;
export 'night_sleep.dart';

/// Where a day's night heart rate came from.
enum RestingKind {
  /// The mean heart rate inside the night window.
  night,

  /// The store's resting heart rate of the day, for want of night samples.
  store,
}

/// What the health store said about one calendar day (docs/WELLNESS.md
/// §1.3): the night that ended on it and the day's signals. Every field may
/// be missing; the scores use what is there.
class WellnessDay {
  const WellnessDay({
    required this.day,
    this.sleep,
    this.naps,
    this.hrv,
    this.hrvKind,
    this.nightHr,
    this.restingKind,
    this.dayHr,
    this.respiratoryRate,
    this.spo2,
    this.temperature,
    this.temperatureKind,
    this.steps,
    this.activeEnergy,
    this.vo2max,
  });

  /// Reads a stored day. Missing fields, values of the wrong type and keys
  /// this app does not know (a newer app's, synced in) read as nothing.
  factory WellnessDay.fromJson(CalendarDay day, Map<String, Object?> json) {
    final hrv = jsonDouble(json['hrv']);
    final nightHr = jsonDouble(json['nightHr']);
    final temperature = jsonDouble(json['temperature']);
    return WellnessDay(
      day: day,
      sleep: NightSleep.fromJson(json['sleep']),
      naps: jsonInt(json['naps']),
      hrv: hrv,
      hrvKind: hrv == null ? null : jsonEnum(HrvKind.values, json['hrvKind']),
      nightHr: nightHr,
      restingKind: nightHr == null
          ? null
          : jsonEnum(RestingKind.values, json['restingKind']),
      dayHr: jsonDouble(json['dayHr']),
      respiratoryRate: jsonDouble(json['respiratoryRate']),
      spo2: jsonDouble(json['spo2']),
      temperature: temperature,
      temperatureKind: temperature == null
          ? null
          : jsonEnum(TemperatureKind.values, json['temperatureKind']),
      steps: jsonInt(json['steps']),
      activeEnergy: jsonDouble(json['activeEnergy']),
      vo2max: jsonDouble(json['vo2max']),
    );
  }

  final CalendarDay day;

  /// The main sleep of the night that ended on [day]; `null` without one.
  final NightSleep? sleep;

  /// Minutes napped.
  final int? naps;

  /// Mean heart rate variability in the night window, in milliseconds, and
  /// how it was measured.
  final double? hrv;
  final HrvKind? hrvKind;

  /// Mean heart rate in the night window, or the store's resting heart
  /// rate ([restingKind]).
  final double? nightHr;
  final RestingKind? restingKind;

  /// Mean heart rate of the waking day before the night, workouts left out.
  final double? dayHr;

  /// Breaths per minute, SpO₂ in percent and temperature in the night
  /// window. The temperature is in degrees or a deviation from the device's
  /// baseline ([temperatureKind]).
  final double? respiratoryRate;
  final double? spo2;
  final double? temperature;
  final TemperatureKind? temperatureKind;

  /// The day's steps and active energy (kcal); VO₂ max measured that day.
  final int? steps;
  final double? activeEnergy;
  final double? vo2max;

  /// Whether there is anything to keep: a main sleep or any signal.
  bool get hasData => toJson().isNotEmpty;

  /// The stored document (camelCase; missing fields left out). The day is
  /// the row's id, not part of it.
  Map<String, Object?> toJson() => {
    'sleep': ?sleep?.toJson(),
    'naps': ?naps,
    'hrv': ?rounded(hrv),
    if (hrv != null) 'hrvKind': ?hrvKind?.name,
    'nightHr': ?rounded(nightHr),
    if (nightHr != null) 'restingKind': ?restingKind?.name,
    'dayHr': ?rounded(dayHr),
    'respiratoryRate': ?rounded(respiratoryRate),
    'spo2': ?rounded(spo2),
    'temperature': ?rounded(temperature),
    if (temperature != null) 'temperatureKind': ?temperatureKind?.name,
    'steps': ?steps,
    'activeEnergy': ?rounded(activeEnergy, 0),
    'vo2max': ?rounded(vo2max, 1),
  };
}
