import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/body_weight/weight_rate.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

WeighIn _w(CalendarDay day, double kg) =>
    WeighIn(id: day.toIso(), day: day, kilograms: kg);

void main() {
  group('latestWeighInChange', () {
    test('changes since a recent weigh-in', () {
      final change = latestWeighInChange([
        _w(CalendarDay(2026, 10, 1), 83),
        _w(CalendarDay(2026, 10, 5), 82.5),
      ], goal: 80)!;
      expect(change.change, closeTo(-0.5, 1e-9));
      expect(change.trend, WeightTrend.toward);
    });

    // "82.5 kg · Oct 5 · +45.1 kg": never a change across a long gap.
    test('no change when the weigh-in before is months away', () {
      final change = latestWeighInChange([
        _w(CalendarDay(2026, 5, 1), 37.4),
        _w(CalendarDay(2026, 10, 5), 82.5),
      ], goal: null)!;
      expect(change.weighIn.kilograms, 82.5);
      expect(change.change, isNull);
      expect(change.trend, WeightTrend.neutral);
    });

    test('the first weigh-in has no change; none, no answer', () {
      expect(
        latestWeighInChange([
          _w(CalendarDay(2026, 10, 5), 82),
        ], goal: null)!.change,
        isNull,
      );
      expect(latestWeighInChange(const [], goal: null), isNull);
    });
  });

  group('weightRateGap', () {
    final today = CalendarDay(2026, 12, 10);

    // A lifter's trend card asked to "weigh in 3 times over 10 days"
    // while the newest reading was from Oct 5.
    test('the latest weigh-in is older than four weeks', () {
      final weighIns = [
        _w(CalendarDay(2026, 10, 1), 83),
        _w(CalendarDay(2026, 10, 5), 82.5),
      ];
      expect(weightRateOf(weighIns, today: today), isNull);
      expect(weightRateGap(weighIns, today: today), WeightRateGap.noneRecent);
    });

    test('too few recent weigh-ins, or none at all', () {
      expect(
        weightRateGap([_w(CalendarDay(2026, 12, 9), 82)], today: today),
        WeightRateGap.tooFew,
      );
      expect(weightRateGap(const [], today: today), WeightRateGap.noWeighIns);
    });
  });
}
