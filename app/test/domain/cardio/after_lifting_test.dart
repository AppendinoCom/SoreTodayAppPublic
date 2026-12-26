import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/after_lifting.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';

const _on = CardioPrefs(
  weeklyMinutes: 90,
  afterLifting: CardioShape(on: true, minutes: 20),
);

void main() {
  group('afterLiftingMinutes', () {
    test('the set length while the target is not met', () {
      expect(afterLiftingMinutes(_on, minutesLeft: 60), 20);
    });

    test('at most $legDayBlockMinutes after a leg day', () {
      expect(afterLiftingMinutes(_on, minutesLeft: 60, legDay: true), 15);
    });

    test('no more than the week still needs, but not under the minimum', () {
      expect(afterLiftingMinutes(_on, minutesLeft: 12), 12);
      expect(afterLiftingMinutes(_on, minutesLeft: 3), minAfterLiftingMinutes);
    });

    test('none once the target is met, the kind is off, or no target', () {
      expect(afterLiftingMinutes(_on, minutesLeft: 0), isNull);
      expect(
        afterLiftingMinutes(
          _on.copyWith(afterLifting: const CardioShape(minutes: 20)),
          minutesLeft: 60,
        ),
        isNull,
      );
      expect(
        afterLiftingMinutes(_on.copyWith(weeklyMinutes: 0), minutesLeft: 60),
        isNull,
      );
    });
  });

  group('afterLiftingModality', () {
    test('the preferred activity when the gym has it', () {
      final prefs = _on.copyWith(
        afterLifting: const CardioShape(
          on: true,
          minutes: 15,
          activity: CardioModality.rowing,
        ),
      );
      expect(
        afterLiftingModality(prefs, {
          CardioModality.rowing,
          CardioModality.bike,
        }),
        CardioModality.rowing,
      );
    });

    test('a missing preferred activity falls back to a gym machine', () {
      final prefs = _on.copyWith(
        afterLifting: const CardioShape(
          on: true,
          minutes: 15,
          activity: CardioModality.rowing,
        ),
      );
      final pick = afterLiftingModality(prefs, {
        CardioModality.bike,
        CardioModality.outdoorRun,
      });
      expect(pick, CardioModality.bike);
    });

    test('an activity left out is never picked', () {
      final prefs = _on.copyWith(skipped: {CardioModality.bike});
      final pick = afterLiftingModality(prefs, {
        CardioModality.bike,
        CardioModality.treadmill,
      });
      expect(pick, CardioModality.treadmill);
    });
  });

  test('the block has no warm-up', () {
    final session = afterLiftingSession(CardioModality.bike, 12);
    expect(
      session.segments.map((s) => s.kind),
      isNot(contains(SegmentKind.warmup)),
    );
  });
}
