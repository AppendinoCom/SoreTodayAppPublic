import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/body_weight/weight_rate.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

final _today = CalendarDay(2026, 12, 9);

WeighIn _on(int daysAgo, double kg) =>
    WeighIn(id: 'w$daysAgo', day: _today.addDays(-daysAgo), kilograms: kg);

void main() {
  test('a steady loss reads as kilograms a week', () {
    final rate = weightRateOf([
      for (var d = 28; d >= 0; d -= 2) _on(d, 90 - (28 - d) / 7 * 0.5),
    ], today: _today)!;
    expect(rate.kilogramsPerWeek, closeTo(-0.5, 1e-9));
    expect(rate.latest.kilograms, closeTo(88, 1e-9));
    expect(rate.days, 28);
  });

  test('one heavy morning moves the rate little', () {
    final weighIns = [
      for (var d = 28; d >= 0; d -= 2) _on(d, d == 0 ? 82 : 80),
    ];
    final rate = weightRateOf(weighIns, today: _today)!;
    expect(rate.kilogramsPerWeek, inInclusiveRange(0, 0.25));
  });

  test('too few weigh-ins or too short a span give no rate', () {
    expect(weightRateOf([_on(20, 80), _on(0, 79)], today: _today), isNull);
    expect(
      weightRateOf([_on(6, 80), _on(3, 79.5), _on(0, 79)], today: _today),
      isNull,
    );
  });

  test('weigh-ins before the window are left out', () {
    final rate = weightRateOf([
      _on(60, 100),
      _on(20, 80),
      _on(10, 80),
      _on(0, 80),
    ], today: _today)!;
    expect(rate.kilogramsPerWeek, 0);
    expect(rate.weighIns, 3);
  });

  test('weeks to the goal only when moving toward it', () {
    final losing = weightRateOf([
      for (var d = 28; d >= 0; d -= 7) _on(d, 84 - (28 - d) / 7),
    ], today: _today)!;
    expect(losing.weeksTo(76), closeTo(4, 1e-9));
    expect(losing.weeksTo(90), isNull);
    expect(losing.weeksTo(80), isNull);
  });
}
