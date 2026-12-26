/// Where the lifter's days and weeks begin, as the server counts them.
///
/// The app syncs two settings so the API counts a late workout on the same
/// day and in the same week as this phone does (fixtures/lifter-calendar.json
/// pins the rule on both sides).
library;

/// Minutes east of UTC of this phone when it last wrote the setting.
const utcOffsetSetting = 'calendar.utcOffsetMinutes';

/// The first day of the week, ISO numbering (1 Monday … 7 Sunday), which is
/// also how `DateTime` numbers weekdays.
const firstWeekdaySetting = 'calendar.firstWeekday';

/// The two settings for a phone at [now] whose weeks begin on [firstWeekday].
Map<String, int> calendarSettings(DateTime now, int firstWeekday) => {
  utcOffsetSetting: now.timeZoneOffset.inMinutes,
  firstWeekdaySetting: firstWeekday,
};

/// The calendar day, `2026-12-21`, of [moment] for a phone [utcOffsetMinutes]
/// east of UTC.
String localDayOf(DateTime moment, int utcOffsetMinutes) =>
    _day(moment.toUtc().add(Duration(minutes: utcOffsetMinutes)));

/// The first day of the week holding [day] (`2026-12-21`) when weeks begin
/// on [firstWeekday].
String weekStartOf(String day, int firstWeekday) {
  final date = DateTime.parse('${day}T00:00:00Z');
  return _day(
    date.subtract(Duration(days: (date.weekday - firstWeekday + 7) % 7)),
  );
}

String _day(DateTime utc) =>
    '${utc.year.toString().padLeft(4, '0')}-'
    '${utc.month.toString().padLeft(2, '0')}-'
    '${utc.day.toString().padLeft(2, '0')}';
