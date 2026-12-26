import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_advice.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';
import 'package:soretoday/domain/wellness/training_load.dart';

import 'readiness_plan_fixtures.dart';

/// The line of a day (docs/WELLNESS.md §3.4, READINESS_PLAN.md §11.2),
/// the first that applies.
ReadinessLine _line(
  Readiness r, {
  bool hard = false,
  bool lifting = false,
  bool cardio = false,
  LoadStatus? load,
  double debt = 0,
  List<ReadinessBand?> before = const [],
}) => readinessLineOf(
  readiness: r,
  hardSessionPlanned: hard,
  liftingPlanned: lifting || hard,
  cardioPlanned: cardio,
  holdZone: inHoldZone(r),
  load: load,
  sleepDebt: debt,
  before: before,
);

void main() {
  group('one test per line', () {
    test('1 body signals off', () {
      expect(_line(withWarnings(highDay)), ReadinessLine.bodySignalsOff);
    });

    test('2 Low with a hard session planned', () {
      expect(_line(lowDay, hard: true), ReadinessLine.lowHardSession);
    });

    test('3 Low', () {
      expect(_line(lowDay, lifting: true), ReadinessLine.low);
    });

    test('4 Overreaching', () {
      expect(
        _line(moderateDay, load: LoadStatus.overreaching),
        ReadinessLine.overreaching,
      );
    });

    test('5 sleep debt over two hours, not at two hours', () {
      expect(_line(highDay, debt: 121), ReadinessLine.sleepDebt);
      expect(_line(highDay, debt: 120), isNot(ReadinessLine.sleepDebt));
    });

    test('6 High after two lower days', () {
      expect(
        _line(highDay, before: [ReadinessBand.moderate, ReadinessBand.low]),
        ReadinessLine.bouncedBack,
      );
      expect(
        _line(highDay, before: [ReadinessBand.moderate, ReadinessBand.high]),
        ReadinessLine.highFree,
      );
      expect(
        _line(highDay, before: [ReadinessBand.low, null]),
        ReadinessLine.highFree,
      );
    });

    test('7 Moderate in the hold zone, whatever is planned', () {
      expect(_line(holdDay), ReadinessLine.moderateHold);
      expect(_line(holdDay, lifting: true), ReadinessLine.moderateHold);
    });

    test('8 Moderate with lifting planned', () {
      expect(_line(moderateDay, lifting: true), ReadinessLine.moderate);
      expect(
        _line(moderateDay, lifting: true, cardio: true),
        ReadinessLine.moderate,
      );
    });

    test('9 Moderate with only cardio planned', () {
      expect(_line(moderateDay, cardio: true), ReadinessLine.moderateCardio);
    });

    test('10 Moderate with nothing planned', () {
      expect(_line(moderateDay), ReadinessLine.moderateFree);
    });

    test('11 High with lifting or cardio planned', () {
      expect(_line(highDay, lifting: true), ReadinessLine.high);
      expect(_line(highDay, cardio: true), ReadinessLine.high);
    });

    test('12 High with nothing planned', () {
      expect(_line(highDay), ReadinessLine.highFree);
    });
  });

  group('the order', () {
    test('body signals off before Low', () {
      expect(_line(withWarnings(lowDay)), ReadinessLine.bodySignalsOff);
    });

    test('Low before Overreaching and sleep debt', () {
      expect(
        _line(lowDay, load: LoadStatus.overreaching, debt: 300),
        ReadinessLine.low,
      );
    });

    test('Overreaching before sleep debt', () {
      expect(
        _line(highDay, load: LoadStatus.overreaching, debt: 300),
        ReadinessLine.overreaching,
      );
    });

    test('sleep debt before High after two lower days', () {
      expect(
        _line(
          highDay,
          debt: 300,
          before: [ReadinessBand.low, ReadinessBand.low],
        ),
        ReadinessLine.sleepDebt,
      );
    });

    test('lines 1–6 before the hold zone', () {
      expect(
        _line(holdDay, load: LoadStatus.overreaching),
        ReadinessLine.overreaching,
      );
      expect(_line(holdDay, debt: 200), ReadinessLine.sleepDebt);
    });

    test('High after two lower days before a planned session', () {
      expect(
        _line(
          highDay,
          lifting: true,
          before: [ReadinessBand.low, ReadinessBand.moderate],
        ),
        ReadinessLine.bouncedBack,
      );
    });

    test('there is a line whenever there is a Readiness', () {
      for (final r in [highDay, moderateDay, holdDay, lowDay]) {
        for (final lifting in [false, true]) {
          for (final cardio in [false, true]) {
            expect(
              () => _line(r, lifting: lifting, cardio: cardio),
              returnsNormally,
            );
          }
        }
      }
    });
  });
}
