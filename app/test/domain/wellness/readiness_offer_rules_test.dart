import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/readiness_confidence.dart';
import 'package:soretoday/domain/wellness/readiness_offer.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';

import 'readiness_plan_fixtures.dart';

/// Which offer a day gets and when an answer stands
/// (READINESS_PLAN.md §11.3, §11.13 slice 2).
void main() {
  const on = ReadinessPlanSettings(adjusts: true);
  const allOn = ReadinessPlanSwitches(holdOffer: true, cardioOffer: true);

  ReadinessOffer? offer(
    Readiness readiness, {
    bool lifting = true,
    bool cardio = false,
    ReadinessBand? yesterday,
    ReadinessPlanSwitches switches = allOn,
  }) => readinessOfferOf(
    readinessPlanOf(
      readiness: readiness,
      yesterday: yesterday,
      liftingPlanned: lifting,
      cardioPlanned: cardio,
      settings: on,
    ),
    liftingPlanned: lifting,
    cardioPlanned: cardio,
    switches: switches,
  );

  group('the offer of each level', () {
    test('Low with lifting: Lighter today?, Go lighter first', () {
      final o = offer(lowDay)!;
      expect(o.kind, ReadinessOfferKind.lighter);
      expect(o.choices, [
        ReadinessChoice.lighter,
        ReadinessChoice.move,
        ReadinessChoice.asPlanned,
      ]);
    });

    test('Low two days running: Easier today?, Rest today first', () {
      final o = offer(lowDay, yesterday: ReadinessBand.low)!;
      expect(o.kind, ReadinessOfferKind.restFirst);
      expect(o.choices.first, ReadinessChoice.rest);
      expect(o.choices, hasLength(4));
    });

    test('hold zone: Keep your weights today?, two buttons', () {
      final o = offer(holdDay)!;
      expect(o.kind, ReadinessOfferKind.hold);
      expect(o.choices, [ReadinessChoice.hold, ReadinessChoice.asPlanned]);
    });

    test('Low with only cardio: Easier cardio today?', () {
      final o = offer(lowDay, lifting: false, cardio: true)!;
      expect(o.kind, ReadinessOfferKind.cardio);
      expect(o.choices.first, ReadinessChoice.lighter);
    });

    test('a Low from soreness alone is a hold day, not a lighter one', () {
      final sore = fromCheckIn(rested: 2, soreness: 5);
      expect(sore.band, ReadinessBand.low);
      expect(offer(sore)!.kind, ReadinessOfferKind.hold);
      expect(
        offer(sore, switches: ReadinessPlanSwitches.shipped)!.kind,
        ReadinessOfferKind.hold,
      );
    });

    test('nothing on an ordinary day or with nothing planned', () {
      expect(offer(moderateDay), isNull);
      expect(offer(highDay), isNull);
      expect(offer(lowDay, lifting: false), isNull);
    });

    test('the confidence travels with the offer', () {
      expect(offer(lowDay)!.confidence, ReadinessConfidence.checkInOnly);
    });
  });

  test('a hold-zone day with only cardio planned has no weights to keep', () {
    expect(offer(holdDay, lifting: false, cardio: true), isNull);
  });

  group('switched off until their slice', () {
    const shipped = ReadinessPlanSwitches.shipped;

    test('hold is on since slice 3, cardio only since slice 4', () {
      expect(shipped.holdOffer, isTrue);
      expect(shipped.cardioOffer, isTrue);
      expect(offer(holdDay, switches: shipped)!.kind, ReadinessOfferKind.hold);
      expect(
        offer(lowDay, lifting: false, cardio: true, switches: shipped)!.kind,
        ReadinessOfferKind.cardio,
      );
      expect(
        offer(
          lowDay,
          lifting: false,
          cardio: true,
          switches: const ReadinessPlanSwitches(holdOffer: true),
        ),
        isNull,
      );
    });

    test('the Low offer for lifting is on', () {
      expect(
        offer(lowDay, switches: shipped)!.kind,
        ReadinessOfferKind.lighter,
      );
    });
  });

  group('an answer stands until a stronger level', () {
    ReadinessAnswer answered(ReadinessLevel level, {bool restFirst = false}) =>
        ReadinessAnswer(
          level: level,
          choice: ReadinessChoice.asPlanned,
          restFirst: restFirst,
        );

    test('hold, then lighter: asks again', () {
      expect(
        answerStands(
          answered(ReadinessLevel.hold),
          level: ReadinessLevel.lighter,
          restFirst: false,
        ),
        isFalse,
      );
    });

    test('lighter, then body signals off (rest first): asks again', () {
      expect(
        answerStands(
          answered(ReadinessLevel.lighter),
          level: ReadinessLevel.lighter,
          restFirst: true,
        ),
        isFalse,
      );
    });

    test('the same or a milder level never takes it back', () {
      for (final (level, restFirst) in [
        (ReadinessLevel.lighter, false),
        (ReadinessLevel.hold, false),
        (ReadinessLevel.asPlanned, false),
      ]) {
        expect(
          answerStands(
            answered(ReadinessLevel.lighter),
            level: level,
            restFirst: restFirst,
          ),
          isTrue,
          reason: '$level',
        );
      }
    });
  });
}
