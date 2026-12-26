import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_focus.dart';
import 'package:soretoday/domain/wellness/focus_day_line.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_advice.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';
import 'package:soretoday/domain/wellness/training_load.dart';

import 'readiness_plan_fixtures.dart';

/// The day's line in [focus] (docs/APP_FOCUS.md 3.3).
ReadinessLine? _line(
  Readiness r, {
  AppFocus focus = AppFocus.wellness,
  bool hard = false,
  bool lifting = false,
  LoadStatus? load,
  double debt = 0,
  List<ReadinessBand?> before = const [],
}) => focusDayLineOf(
  focus: focus,
  readiness: r,
  hardSessionPlanned: hard,
  liftingPlanned: lifting || hard,
  cardioPlanned: false,
  holdZone: inHoldZone(r),
  load: load,
  sleepDebt: debt,
  before: before,
);

void main() {
  group('Wellness focus: the five lines of 3.3, in order', () {
    test('body signals off comes first', () {
      expect(
        _line(withWarnings(lowDay), debt: 300),
        ReadinessLine.bodySignalsOff,
      );
    });

    test('Low, even with a hard session in the plan (none in this focus)', () {
      expect(_line(lowDay, hard: true), ReadinessLine.low);
    });

    test('Overreaching before the sleep debt', () {
      expect(
        _line(moderateDay, load: LoadStatus.overreaching, debt: 300),
        ReadinessLine.overreaching,
      );
    });

    test('sleep debt over two hours', () {
      expect(_line(highDay, debt: 121), ReadinessLine.sleepDebt);
      expect(_line(highDay, debt: 120), isNull);
    });

    test('High after two Moderate or Low days', () {
      expect(
        _line(highDay, before: [ReadinessBand.moderate, ReadinessBand.low]),
        ReadinessLine.bouncedBack,
      );
    });

    test('otherwise none: an ordinary day says nothing', () {
      expect(_line(highDay), isNull);
      expect(_line(moderateDay), isNull);
      expect(_line(moderateDay, lifting: true), isNull);
    });
  });

  group('Workouts focus keeps the lines Today always had', () {
    test('Low with a hard session planned', () {
      expect(
        _line(lowDay, focus: AppFocus.workouts, hard: true),
        ReadinessLine.lowHardSession,
      );
    });

    test('an ordinary day still has its line', () {
      expect(_line(highDay, focus: AppFocus.workouts), ReadinessLine.highFree);
      expect(
        _line(moderateDay, focus: AppFocus.workouts, lifting: true),
        isNot(isNull),
      );
    });
  });
}
