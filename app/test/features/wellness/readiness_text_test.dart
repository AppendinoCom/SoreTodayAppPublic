import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_advice.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/training_load.dart';
import 'package:soretoday/features/wellness/readiness/plan_today.dart';
import 'package:soretoday/features/wellness/readiness/readiness_providers.dart';
import 'package:soretoday/features/wellness/readiness/readiness_text.dart';
import 'package:soretoday/features/wellness/wellness_text.dart';
import 'package:soretoday/l10n/generated/app_localizations_en.dart';

/// What the answered line reads of a day.
class _Day extends Fake implements ReadinessView {
  _Day(this.chose, {String? lifting, this.started = false})
    : plan = PlanToday(liftingName: lifting);

  @override
  final ReadinessChoice? chose;
  @override
  final PlanToday plan;
  @override
  final bool started;
}

void main() {
  final l10n = AppLocalizationsEn();

  group('the answer to the offer', () {
    String? line(_Day day) => answeredLineText(l10n, day);

    test('names the session it is about', () {
      expect(
        line(_Day(ReadinessChoice.lighter, lifting: 'Upper')),
        'Upper is lighter today.',
      );
      expect(
        line(_Day(ReadinessChoice.rest, lifting: 'Upper')),
        'Resting today. Upper stays in your plan.',
      );
    });

    test('with nothing left today names nothing', () {
      expect(line(_Day(ReadinessChoice.lighter)), isNull);
      expect(line(_Day(ReadinessChoice.hold)), isNull);
      expect(line(_Day(ReadinessChoice.rest)), 'Resting today.');
      expect(line(_Day(ReadinessChoice.move)), 'Moved to tomorrow.');
    });

    test('is over once a workout took it, whatever else is planned', () {
      for (final chose in [ReadinessChoice.lighter, ReadinessChoice.hold]) {
        expect(line(_Day(chose, lifting: 'Arms', started: true)), isNull);
      }
    });
  });

  test('the range of each band', () {
    String range(ReadinessBand band) => rangeText(l10n, strainTargetOf(band));
    expect(range(ReadinessBand.high), "Today's range 55–75");
    expect(range(ReadinessBand.moderate), "Today's range 40–60");
    expect(range(ReadinessBand.low), "Today's range up to 35");
  });

  test('a push while not recovering well says so', () {
    expect(
      loadStatusLine(l10n, LoadStatus.pushing, notRecovering: true),
      l10n.rdLinePushingNotRecovering,
    );
    expect(
      loadStatusLine(l10n, LoadStatus.overreaching, notRecovering: true),
      l10n.rdLineOverreachingNotRecovering,
    );
    expect(loadStatusLine(l10n, LoadStatus.pushing), l10n.wlLinePushing);
    // Only Pushing and Overreaching carry it.
    expect(
      loadStatusLine(l10n, LoadStatus.steady, notRecovering: true),
      l10n.wlLineSteady,
    );
  });
}
