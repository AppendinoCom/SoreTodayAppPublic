import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/calendar/lifter_calendar.dart';

void main() {
  final shared = jsonDecode(
    File('../fixtures/lifter-calendar.json').readAsStringSync(),
  ) as Map<String, Object?>;

  group('the lifter calendar, as the API counts it', () {
    for (final raw in shared['cases']! as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      test(c['name']! as String, () {
        final day = localDayOf(
          DateTime.parse(c['moment']! as String),
          c['utcOffsetMinutes']! as int,
        );
        expect(day, c['day']);
        expect(weekStartOf(day, c['firstWeekday']! as int), c['weekStart']);
      });
    }
  });

  test('the settings hold the offset and the first weekday', () {
    final now = DateTime.now();
    expect(calendarSettings(now, DateTime.sunday), {
      utcOffsetSetting: now.timeZoneOffset.inMinutes,
      firstWeekdaySetting: 7,
    });
  });
}
