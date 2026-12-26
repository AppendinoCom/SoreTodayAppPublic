import 'foreign_history.dart';

/// Kilograms in a pound, exactly.
const kilogramsPerPound = 0.45359237;

/// A number from a cell: `82.5`, `82,5`, ` 100 `. `null` for an empty cell
/// or anything that is not a number.
double? numberOf(String cell) {
  final text = cell.trim().replaceAll(' ', '');
  if (text.isEmpty) return null;
  final value = double.tryParse(text.replaceAll(',', '.'));
  return value == null || value.isNaN || value.isInfinite ? null : value;
}

/// A whole number of repetitions or seconds; `null` for none or zero.
int? countOf(String cell) {
  final value = numberOf(cell);
  if (value == null || value <= 0) return null;
  return value.round();
}

/// A weight in kilograms, to the gram; `null` for none or zero.
double? kilogramsOf(String cell, ForeignWeightUnit unit) {
  final value = numberOf(cell);
  if (value == null || value <= 0) return null;
  final kilograms = unit == ForeignWeightUnit.lb
      ? value * kilogramsPerPound
      : value;
  return (kilograms * 1000).round() / 1000;
}

/// The unit a cell like `kgs`, `lbs` or `Weight (lbs)` names, if any.
ForeignWeightUnit? weightUnitOf(String text) {
  final words = text.toLowerCase();
  if (RegExp(r'\b(lb|lbs|pounds?)\b').hasMatch(words)) {
    return ForeignWeightUnit.lb;
  }
  if (RegExp(r'\b(kg|kgs|kilos?|kilograms?)\b').hasMatch(words)) {
    return ForeignWeightUnit.kg;
  }
  return null;
}

const _metersPer = {
  'm': 1.0,
  'meter': 1.0,
  'meters': 1.0,
  'metres': 1.0,
  'km': 1000.0,
  'kms': 1000.0,
  'kilometers': 1000.0,
  'kilometres': 1000.0,
  'mi': 1609.344,
  'mile': 1609.344,
  'miles': 1609.344,
  'ft': 0.3048,
  'feet': 0.3048,
  'yd': 0.9144,
  'yds': 0.9144,
  'yards': 0.9144,
  'cm': 0.01,
};

/// A distance in meters from a value and the unit it is in; `null` for
/// none, zero or a unit this app does not know.
double? metersOf(String cell, String unit) {
  final value = numberOf(cell);
  final per = _metersPer[unit.trim().toLowerCase()];
  if (value == null || value <= 0 || per == null) return null;
  return (value * per * 10).round() / 10;
}

/// A span of time in seconds: `90`, `1:30`, `0:01:30`, `1h 5m`, `45m`,
/// `30s`. `null` for none or zero.
int? secondsOf(String cell) {
  final text = cell.trim().toLowerCase();
  if (text.isEmpty) return null;
  int? seconds;
  if (text.contains(':')) {
    final parts = [for (final part in text.split(':')) int.tryParse(part)];
    if (parts.contains(null) || parts.length > 3) return null;
    seconds = parts.fold<int>(0, (total, part) => total * 60 + part!);
  } else if (RegExp('[hms]').hasMatch(text)) {
    int unit(String letter) =>
        int.tryParse(
          RegExp('(\\d+)\\s*$letter').firstMatch(text)?.group(1) ?? '',
        ) ??
        0;
    seconds = unit('h') * 3600 + unit('m') * 60 + unit('s');
  } else {
    seconds = numberOf(text)?.round();
  }
  return seconds == null || seconds <= 0 ? null : seconds;
}

/// An effort rating; `null` for an empty cell or a value off the scale.
/// RPE has no zero, so a zero there means "not rated"; RIR 0 is a set
/// taken to failure and is kept.
double? effortOf(String cell, {required bool zeroIsRating}) {
  final value = numberOf(cell);
  if (value == null || value < 0 || value > 10) return null;
  if (value == 0 && !zeroIsRating) return null;
  return value;
}

const _months = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

final _isoDate = RegExp(
  r'^(\d{4})-(\d{1,2})-(\d{1,2})(?:[T ](\d{1,2}):(\d{2})(?::(\d{2}))?)?',
);
final _dayMonthYear = RegExp(
  r'^(\d{1,2})\s+([a-z]{3})[a-z]*\.?\s+(\d{4})(?:,?\s+(\d{1,2}):(\d{2}))?',
);
final _monthDayYear = RegExp(
  r'^([a-z]{3})[a-z]*\.?\s+(\d{1,2}),?\s+(\d{4})(?:,?\s+(\d{1,2}):(\d{2}))?',
);
final _zoned = RegExp(
  r'^\d{4}-\d{2}-\d{2}[t ]\d{2}:\d{2}.*(z|[+-]\d{2}:?\d{2})$',
);

/// A moment from a cell as these apps write it, on the clock of the phone
/// it was logged on: `2024-03-07 18:20:05`, `2024-03-07`,
/// `7 Mar 2024, 18:20`, `Mar 7, 2024, 18:20`. A moment written with a
/// zone (`…T18:20:05Z`) is taken in that zone and shown on this phone's
/// clock. `null` when it is none of these.
DateTime? momentOf(String cell) {
  final text = cell.trim().toLowerCase();
  if (_zoned.hasMatch(text)) {
    return DateTime.tryParse(cell.trim())?.toLocal();
  }
  final iso = _isoDate.firstMatch(text);
  if (iso != null) {
    return _local([for (var i = 1; i <= 6; i++) iso.group(i)]);
  }
  final dayFirst = _dayMonthYear.firstMatch(text);
  if (dayFirst != null) {
    final month = _months[dayFirst.group(2)];
    if (month == null) return null;
    return _local([
      dayFirst.group(3),
      '$month',
      dayFirst.group(1),
      dayFirst.group(4),
      dayFirst.group(5),
    ]);
  }
  final monthFirst = _monthDayYear.firstMatch(text);
  if (monthFirst != null) {
    final month = _months[monthFirst.group(1)];
    if (month == null) return null;
    return _local([
      monthFirst.group(3),
      '$month',
      monthFirst.group(2),
      monthFirst.group(4),
      monthFirst.group(5),
    ]);
  }
  return null;
}

/// Year, month, day and an optional time; a day without a time is put at
/// noon, so no time zone moves it to another day.
DateTime? _local(List<String?> parts) {
  final numbers = [for (final part in parts) int.tryParse(part ?? '')];
  final [year, month, day, ...time] = numbers;
  if (year == null || month == null || day == null) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final hour = time.isNotEmpty ? time[0] : null;
  final minute = time.length > 1 ? time[1] : null;
  final second = time.length > 2 ? time[2] : null;
  return DateTime(
    year,
    month,
    day,
    hour ?? 12,
    hour == null ? 0 : minute ?? 0,
    hour == null ? 0 : second ?? 0,
  );
}

/// A cell's text, or `null` when it is empty.
String? textOf(String cell) {
  final text = cell.trim();
  return text.isEmpty ? null : text;
}
