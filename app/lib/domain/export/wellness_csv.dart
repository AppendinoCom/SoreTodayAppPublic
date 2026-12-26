import '../week_plan/calendar_day.dart';
import '../wellness/check_in.dart';
import '../wellness/readiness_answer.dart';
import '../wellness/wellness_day.dart';
import 'csv_format.dart';

const wellnessFileName = 'wellness.csv';

/// The columns of `wellness.csv` (docs/WELLNESS.md §1.7): the date, the
/// night, the day's values, the check-in answers, the Sleep score,
/// Readiness and Strain of the day as calculated at export, and what the
/// lifter answered to the day's Readiness offer (READINESS_PLAN.md §11.8).
abstract final class WellnessColumns {
  static const all = [
    'date',
    'bedtime',
    'wake_time',
    'asleep_min',
    'in_bed_min',
    'deep_min',
    'rem_min',
    'light_min',
    'awake_min',
    'awakenings',
    'sleep_source',
    'hrv_ms',
    'hrv_kind',
    'night_hr_bpm',
    'resting_kind',
    'respiratory_rate',
    'spo2_pct',
    'temperature_c',
    'temperature_kind',
    'steps',
    'active_energy_kcal',
    'vo2max',
    'checkin_soreness',
    'checkin_rested',
    'checkin_stress',
    'checkin_bedtime',
    'checkin_wake_time',
    'checkin_sleep_quality',
    'checkin_resting_hr_bpm',
    'checkin_hrv_ms',
    'sleep_score',
    'readiness',
    'strain',
    'readiness_answer',
  ];
}

/// One row per day with a stored day or a check-in ([checkIns]), oldest
/// first, with the [sleep] score (by day) where the night has one, the
/// [readiness] score where the day has one and [strain] where there was
/// training, and the lifter's answer to the day's Readiness offer
/// ([choices], `hold`, `lighter`, `asPlanned`, `move` or `rest`) where
/// there is one; `null` with neither a day nor a check-in stored. An answer
/// alone makes no row.
String? wellnessCsv(
  List<WellnessDay> days,
  Map<CalendarDay, int> strain, {
  List<CheckIn> checkIns = const [],
  Map<CalendarDay, int> sleep = const {},
  Map<CalendarDay, int> readiness = const {},
  Map<CalendarDay, ReadinessChoice> choices = const {},
}) {
  final byDay = {for (final day in days) day.day: day};
  final answers = {for (final checkIn in checkIns) checkIn.day: checkIn};
  final dates = {...byDay.keys, ...answers.keys}.toList()..sort();
  if (dates.isEmpty) return null;
  final out = StringBuffer(csvByteOrderMark);
  writeCsvRecord(out, WellnessColumns.all);
  for (final date in dates) {
    writeCsvRecord(out, [
      date.toIso(),
      ..._dayCells(byDay[date]),
      ..._checkInCells(answers[date]),
      _whole(sleep[date]),
      _whole(readiness[date]),
      _whole(strain[date]),
      choices[date]?.name ?? '',
    ]);
  }
  return out.toString();
}

String _whole(int? value) => value == null ? '' : '$value';

/// The night and the values of [day]; empty cells without one.
List<String> _dayCells(WellnessDay? day) {
  final night = day?.sleep;
  return [
    csvMoment(night?.start),
    csvMoment(night?.end),
    _whole(night?.asleepMinutes),
    _whole(night?.inBedMinutes),
    _whole(night?.deepMinutes),
    _whole(night?.remMinutes),
    _whole(night?.lightMinutes),
    _whole(night?.awakeMinutes),
    _whole(night?.awakenings),
    night?.source ?? '',
    csvNumber(day?.hrv, decimals: 1),
    day?.hrvKind?.name ?? '',
    csvNumber(day?.nightHr, decimals: 1),
    day?.restingKind?.name ?? '',
    csvNumber(day?.respiratoryRate, decimals: 1),
    csvNumber(day?.spo2, decimals: 1),
    csvNumber(day?.temperature, decimals: 2),
    day?.temperatureKind?.name ?? '',
    _whole(day?.steps),
    csvNumber(day?.activeEnergy, decimals: 0),
    csvNumber(day?.vo2max, decimals: 1),
  ];
}

/// The answers of [checkIn]; empty cells without one. Times as `23:00`.
List<String> _checkInCells(CheckIn? checkIn) => [
  _whole(checkIn?.soreness),
  _whole(checkIn?.rested),
  _whole(checkIn?.stress),
  checkIn?.bedtime?.toText() ?? '',
  checkIn?.wakeTime?.toText() ?? '',
  _whole(checkIn?.sleepQuality),
  _whole(checkIn?.restingHr),
  csvNumber(checkIn?.hrv, decimals: 1),
];
