import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/health/body_trend.dart';
import 'package:soretoday/domain/health/health_body.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

BodyValue _v(CalendarDay day, double value) =>
    BodyValue(day, value, fromHealth: true);

void main() {
  final today = CalendarDay(2026, 12, 10);

  test('latest and change over the last three months', () {
    final trend = bodyTrend([
      _v(CalendarDay(2026, 6, 1), 22),
      _v(CalendarDay(2026, 10, 1), 20),
      _v(CalendarDay(2026, 12, 1), 18.5),
    ], today: today)!;
    expect(trend.latest.value, 18.5);
    expect(trend.first.day, CalendarDay(2026, 10, 1));
    expect(trend.change, closeTo(-1.5, 1e-9));
    expect(trend.isRecent, isTrue);
  });

  // A lifter's Body fat card read "+4.2 points since Jul 21, 2015": the
  // change was measured from the first reading ever.
  test('years of body fat compare over three months, not since 2015', () {
    final trend = bodyTrend([
      _v(CalendarDay(2015, 7, 21), 12.8),
      _v(CalendarDay(2020, 1, 1), 15),
      _v(CalendarDay(2026, 9, 20), 16.5),
      _v(CalendarDay(2026, 12, 2), 17),
    ], today: today)!;
    expect(trend.first.day, CalendarDay(2026, 9, 20));
    expect(trend.change, closeTo(0.5, 1e-9));
  });

  test('an old reading still shows, without a change, marked as old', () {
    final trend = bodyTrend([
      _v(CalendarDay(2015, 7, 21), 12.8),
      _v(CalendarDay(2026, 8, 1), 17),
    ], today: today)!;
    expect(trend.latest.value, 17);
    expect(trend.change, isNull);
    expect(trend.isRecent, isFalse);
  });

  test('one reading in the span has no change', () {
    final trend = bodyTrend([
      _v(CalendarDay(2015, 7, 21), 12.8),
      _v(CalendarDay(2026, 12, 1), 17),
    ], today: today)!;
    expect(trend.change, isNull);
    expect(trend.isRecent, isTrue);
  });

  test('no values, no trend', () {
    expect(bodyTrend(const <BodyValue>[], today: today), isNull);
  });
}
