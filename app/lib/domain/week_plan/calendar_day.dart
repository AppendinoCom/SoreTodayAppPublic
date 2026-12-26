/// A day of the calendar where the lifter lives, without a time: what a
/// week plan, a moved workout and a weigh-in are about.
class CalendarDay implements Comparable<CalendarDay> {
  CalendarDay(int year, int month, int day)
    : _date = DateTime.utc(year, month, day);

  /// The day [moment] falls on in the device's time zone.
  factory CalendarDay.of(DateTime moment) {
    final local = moment.toLocal();
    return CalendarDay(local.year, local.month, local.day);
  }

  /// Reads `2026-12-05`; throws a [FormatException] for anything else.
  factory CalendarDay.parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) throw FormatException('Not a day: $text');
    return CalendarDay(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
  }

  /// The day of [text] (`YYYY-MM-DD`); `null` when it is not one.
  static CalendarDay? tryParse(String text) =>
      _pattern.hasMatch(text) ? CalendarDay.parse(text) : null;

  static final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Midnight in UTC, so adding days never trips over a change of clocks.
  final DateTime _date;

  int get year => _date.year;
  int get month => _date.month;
  int get day => _date.day;

  /// 1 is Monday, 7 is Sunday.
  int get weekday => _date.weekday;

  CalendarDay addDays(int days) {
    final moved = _date.add(Duration(days: days));
    return CalendarDay(moved.year, moved.month, moved.day);
  }

  /// The Monday of its week. Weeks run Monday to Sunday.
  CalendarDay get weekStart => addDays(1 - weekday);

  /// The seven days of its week, Monday first.
  List<CalendarDay> get week => [
    for (var offset = 0; offset < 7; offset++) weekStart.addDays(offset),
  ];

  bool isSameWeek(CalendarDay other) => weekStart == other.weekStart;

  /// Days from this one to [other]; negative when [other] is earlier.
  int daysUntil(CalendarDay other) => other._date.difference(_date).inDays;

  bool isBefore(CalendarDay other) => compareTo(other) < 0;

  bool isAfter(CalendarDay other) => compareTo(other) > 0;

  /// [hour] and [minute] of this day in the device's time zone.
  DateTime at(int hour, int minute) => DateTime(year, month, day, hour, minute);

  /// `2026-12-05`.
  String toIso() {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${year.toString().padLeft(4, '0')}-${two(month)}-${two(day)}';
  }

  @override
  int compareTo(CalendarDay other) => _date.compareTo(other._date);

  @override
  bool operator ==(Object other) =>
      other is CalendarDay && other._date == _date;

  @override
  int get hashCode => _date.hashCode;

  @override
  String toString() => toIso();
}
