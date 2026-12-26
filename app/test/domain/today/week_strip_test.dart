import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/today/week_strip.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

/// Wednesday 9 December 2026.
final _wed = CalendarDay(2026, 12, 9);

void main() {
  group('the week strip', () {
    final strip = weekStrip(
      today: _wed,
      trained: {_wed.addDays(-2), _wed},
      planned: {
        _wed.addDays(-1): {PlannedKind.strength},
        _wed: {PlannedKind.strength},
        _wed.addDays(1): {PlannedKind.cardio, PlannedKind.strength},
        _wed.addDays(2): {PlannedKind.cardio},
        _wed.addDays(3): {PlannedKind.rest},
      },
    );

    test('runs Monday to Sunday with today marked', () {
      expect(strip, hasLength(7));
      expect(strip.first.day, _wed.addDays(-2));
      expect(
        [for (final d in strip) d.isToday],
        [false, false, true, false, false, false, false],
      );
    });

    test('trained, lifting, cardio and free days', () {
      expect(
        [for (final d in strip) d.mark],
        [
          StripMark.trained,
          // Planned yesterday, not trained: the strip shows what happened.
          StripMark.free,
          StripMark.trained,
          StripMark.lifting,
          StripMark.cardio,
          StripMark.free,
          StripMark.free,
        ],
      );
    });
  });

  group('recovery', () {
    test('nothing trained lately: no line', () {
      expect(recoveryLine(RecoveryState.fresh(DateTime(2026, 12, 9))), isNull);
    });

    test('legs tired, upper body fresh', () {
      final at = DateTime(2026, 12, 9, 9);
      final state = RecoveryState(at, {
        for (final m in RecoveryState.fresh(at).muscles)
          m.muscle: MuscleRecovery(
            muscle: m.muscle,
            freshness: muscleRegionOf(m.muscle) == MuscleRegion.legs ? 0.3 : 1,
            lastTrainedAt: at.subtract(const Duration(days: 1)),
            readyAt: muscleRegionOf(m.muscle) == MuscleRegion.legs
                ? at.add(const Duration(days: 1))
                : null,
          ),
      });
      expect(recoveryLine(state), (legsFresh: false, upperFresh: true));
      final parts = partRecovery(state);
      expect([for (final p in parts) p.part], BodyPart.values);
      expect(parts.first.isFresh, isFalse);
      expect(parts.first.readyAt, at.add(const Duration(days: 1)));
      expect(parts[1].isFresh, isTrue);
      expect(parts[1].readyAt, isNull);
    });
  });
}
