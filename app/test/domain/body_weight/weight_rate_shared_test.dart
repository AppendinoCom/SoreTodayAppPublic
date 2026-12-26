import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/body_weight/weight_rate.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../cardio/shared_cases.dart';

/// The cases the API's progress test reads too
/// (`fixtures/body-weight-rate.json`): the app is the reference.
void main() {
  for (final json in casesOf(sharedFile('body-weight-rate'), 'cases')) {
    test(json['name']! as String, () {
      final goal = (json['goal']! as num).toDouble();
      final weighIns = [
        for (final (i, weighIn) in casesOf(json, 'weighIns').indexed)
          WeighIn(
            id: '$i',
            day: CalendarDay.parse(weighIn['day']! as String),
            kilograms: (weighIn['kilograms']! as num).toDouble(),
          ),
      ];
      final expected = json['expected']! as Json;
      final rate = weightRateOf(
        weighIns,
        today: CalendarDay.parse(json['today']! as String),
      );
      final wanted = expected['rate'] as Json?;
      expect(rate == null, wanted == null);
      if (rate != null && wanted != null) {
        expect(
          rate.kilogramsPerWeek,
          closeTo(wanted['kilogramsPerWeek']! as num, 1e-9),
        );
        expect(rate.weighIns, wanted['weighIns']);
        expect(rate.days, wanted['days']);
      }
      final weeks = expected['weeksToGoal'] as num?;
      expect(
        rate?.weeksTo(goal),
        weeks == null ? isNull : closeTo(weeks, 1e-9),
      );
      expect(
        latestWeighInChange(weighIns, goal: goal)!.trend.name,
        expected['direction'],
      );
    });
  }
}
