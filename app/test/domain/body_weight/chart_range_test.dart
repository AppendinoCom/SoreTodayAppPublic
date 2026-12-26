import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body_weight/chart_range.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

void main() {
  final today = CalendarDay(2026, 12, 10);

  test('each range starts that many calendar months back', () {
    expect(ChartRange.month.firstDay(today), CalendarDay(2026, 11, 10));
    expect(ChartRange.threeMonths.firstDay(today), CalendarDay(2026, 9, 10));
    expect(ChartRange.sixMonths.firstDay(today), CalendarDay(2026, 6, 10));
    expect(ChartRange.year.firstDay(today), CalendarDay(2025, 12, 10));
    expect(ChartRange.all.firstDay(today), isNull);
  });

  test('a day the month back does not have is its last day', () {
    expect(
      ChartRange.month.firstDay(CalendarDay(2026, 3, 31)),
      CalendarDay(2026, 2, 28),
    );
    expect(
      ChartRange.threeMonths.firstDay(CalendarDay(2026, 1, 31)),
      CalendarDay(2025, 10, 31),
    );
  });

  test('picks the days on or after the first day', () {
    final days = [
      CalendarDay(2026, 8, 1),
      CalendarDay(2026, 9, 10),
      CalendarDay(2026, 12, 1),
    ];
    expect(ChartRange.threeMonths.pick(days, (d) => d, today), days.skip(1));
    expect(ChartRange.all.pick(days, (d) => d, today), days);
    expect(ChartRange.month.pick(days, (d) => d, today), [days.last]);
  });
}
