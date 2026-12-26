import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

WeighIn _on(int day, double kilograms) =>
    WeighIn(id: 'w$day', day: CalendarDay(2026, 12, day), kilograms: kilograms);

void main() {
  group('trendOf', () {
    test('losing toward a lower goal is toward', () {
      expect(trendOf(before: 82, after: 81.4, goal: 78), WeightTrend.toward);
      expect(trendOf(before: 82, after: 82.6, goal: 78), WeightTrend.away);
    });

    test('gaining toward a higher goal is toward', () {
      expect(trendOf(before: 70, after: 70.8, goal: 75), WeightTrend.toward);
      expect(trendOf(before: 70, after: 69.5, goal: 75), WeightTrend.away);
    });

    test('overshooting counts by the distance left', () {
      expect(trendOf(before: 80.6, after: 79.8, goal: 80), WeightTrend.toward);
      expect(trendOf(before: 80.2, after: 79, goal: 80), WeightTrend.away);
    });

    test('no goal or no real change is neutral', () {
      expect(trendOf(before: 80, after: 79, goal: null), WeightTrend.neutral);
      expect(trendOf(before: 80, after: 80.03, goal: 75), WeightTrend.neutral);
    });
  });

  test('changes are counted from the weigh-in before, oldest first', () {
    final changes = weighInChanges([
      _on(5, 81),
      _on(1, 82),
      _on(3, 81.5),
    ], goal: 78);
    expect([for (final c in changes) c.weighIn.day.day], [1, 3, 5]);
    expect(changes.first.change, isNull);
    expect(changes[1].change, closeTo(-0.5, 1e-9));
    expect(changes[2].trend, WeightTrend.toward);
  });

  test('what is left to the goal comes from the latest weigh-in', () {
    expect(toGoal([_on(1, 82), _on(4, 80.5)], 78), closeTo(-2.5, 1e-9));
    expect(toGoal([_on(1, 70)], 75), 5);
    expect(toGoal(const [], 75), isNull);
    expect(toGoal([_on(1, 70)], null), isNull);
  });

  test('a typed weight takes a comma or a dot and must make sense', () {
    expect(parseBodyWeight('82,4'), 82.4);
    expect(parseBodyWeight(' 180.5 '), 180.5);
    expect(parseBodyWeight(''), isNull);
    expect(parseBodyWeight('0'), isNull);
    expect(parseBodyWeight('abc'), isNull);
    expect(parseBodyWeight('5000'), isNull);
  });

  test('a weigh-in survives JSON', () {
    final weighIn = _on(5, 81.3);
    final back = WeighIn.fromJson(weighIn.toJson());
    expect((back.id, back.day, back.kilograms), ('w5', weighIn.day, 81.3));
  });
}
