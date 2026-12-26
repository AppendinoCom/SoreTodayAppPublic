import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/energy.dart';
import 'package:soretoday/domain/wellness/night_sleep.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';

// The worked examples of docs/WELLNESS.md §7.2.

final _woke = DateTime(2026, 12, 15, 7, 14);

/// The usual bedtime of the board, 11:04 pm: 15 h 50 min after waking,
/// the spec's "15.8 h".
const _bedtime = 23 * 60 + 4;

void main() {
  group('the worked examples of 7.2', () {
    test('morning: 74', () {
      const energy = Energy(readiness: 74, strain: 0, stress: 2, hoursAwake: 3);
      expect(energy.value, 74);
    });

    test('after training: 74 − 26.6 − 0 − 7.5 → 40', () {
      const energy = Energy(
        readiness: 74,
        strain: 59,
        stress: 2,
        hoursAwake: 11,
      );
      expect(energy.trainingPart, closeTo(26.55, 1e-9));
      expect(energy.stressPart, 0);
      expect(energy.awakePart, 7.5);
      expect(energy.value, 40);
    });

    test('late evening: 74 − 26.6 − 17.5 → 30', () {
      const energy = Energy(
        readiness: 74,
        strain: 59,
        stress: 2,
        hoursAwake: 15,
      );
      expect(energy.awakePart, 17.5);
      expect(energy.value, 30);
    });

    test('stressful day: 30 − 8 → 22', () {
      const energy = Energy(
        readiness: 74,
        strain: 59,
        stress: 4,
        hoursAwake: 15,
      );
      expect(energy.stressPart, 8);
      expect(energy.value, 22);
    });

    test('by tonight, session done: 74 − 27 − 19.6 → 27', () {
      final estimate = energyEstimateOf(
        readiness: 74,
        wokeAt: _woke,
        now: DateTime(2026, 12, 15, 18, 14),
        strainSoFar: 60,
        usualBedtime: _bedtime,
      )!;
      final tonight = estimate.tonight!;
      expect(estimate.bedtime, DateTime(2026, 12, 15, 23, 4));
      expect(tonight.hoursAwake, closeTo(15 + 50 / 60, 1e-9));
      expect(tonight.awakePart, closeTo(19.58, 0.01));
      expect(tonight.trainingPart, 27);
      expect(tonight.value, 27);
      expect(estimate.now.value, 40);
    });

    test('by tonight, before the session: 74 − 28.4 − 19.6 → 26', () {
      final estimate = energyEstimateOf(
        readiness: 74,
        wokeAt: _woke,
        now: DateTime(2026, 12, 15, 9, 41),
        strainSoFar: 0,
        strainByTonight: 63,
        stress: 2,
        usualBedtime: _bedtime,
      )!;
      expect(estimate.tonight!.trainingPart, closeTo(28.35, 1e-9));
      expect(estimate.tonight!.value, 26);
      expect(estimate.now.value, 74);
    });

    test('empty: below 0 → 0', () {
      const energy = Energy(
        readiness: 28,
        strain: 40,
        stress: 5,
        hoursAwake: 16,
      );
      expect(energy.exact, lessThan(0));
      expect(energy.value, 0);
    });
  });

  group('the terms', () {
    test('without a stress answer its term is 0', () {
      const energy = Energy(readiness: 74, strain: 0, hoursAwake: 3);
      expect(energy.stressPart, 0);
      expect(energy.value, 74);
    });

    test('stress counts from 3 and stops at 5', () {
      double part(int stress) => Energy(
        readiness: 74,
        strain: 0,
        stress: stress,
        hoursAwake: 0,
      ).stressPart;
      expect([for (var s = 1; s <= 5; s++) part(s)], [0, 0, 4, 8, 12]);
    });

    test('the first 8 hours awake take nothing', () {
      const energy = Energy(readiness: 74, strain: 0, hoursAwake: 8);
      expect(energy.awakePart, 0);
    });

    test('never over 100', () {
      const energy = Energy(readiness: 100, strain: 0, hoursAwake: 0);
      expect(energy.value, 100);
    });
  });

  group('the estimate', () {
    test('none without Readiness or a wake time', () {
      final now = DateTime(2026, 12, 15, 9);
      expect(
        energyEstimateOf(
          readiness: null,
          wokeAt: _woke,
          now: now,
          strainSoFar: 0,
        ),
        isNull,
      );
      expect(
        energyEstimateOf(readiness: 74, wokeAt: null, now: now, strainSoFar: 0),
        isNull,
      );
    });

    test('no By tonight without a usual bedtime', () {
      final estimate = energyEstimateOf(
        readiness: 74,
        wokeAt: _woke,
        now: DateTime(2026, 12, 15, 9),
        strainSoFar: 0,
      )!;
      expect(estimate.tonight, isNull);
    });

    test('a bedtime after midnight falls on the next day', () {
      expect(bedtimeAfter(_woke, 30), DateTime(2026, 12, 16, 0, 30));
    });

    test('past the usual bedtime, tonight counts the hours so far', () {
      final estimate = energyEstimateOf(
        readiness: 74,
        wokeAt: _woke,
        now: DateTime(2026, 12, 16, 0, 14),
        strainSoFar: 0,
        usualBedtime: _bedtime,
      )!;
      expect(estimate.tonight!.hoursAwake, estimate.now.hoursAwake);
    });

    test('before waking, no hours awake', () {
      expect(hoursBetween(_woke, DateTime(2026, 12, 15, 6)), 0);
    });
  });

  group('the wake time', () {
    final day = CalendarDay(2026, 12, 15);

    test('the end of the measured main sleep', () {
      final night = MeasuredNight(
        NightSleep(
          start: DateTime(2026, 12, 14, 23, 24),
          end: _woke,
          asleepFrom: DateTime(2026, 12, 14, 23, 30),
          asleepTo: DateTime(2026, 12, 15, 7),
          asleepMinutes: 432,
          inBedMinutes: 470,
          awakeMinutes: 38,
          awakenings: 1,
          hasStages: false,
        ),
      );
      expect(wokeAtOf(night, day), _woke);
    });

    test('the wake time typed in the check-in', () {
      const night = LoggedNight(
        bedtime: ClockTime(23, 0),
        wakeTime: ClockTime(6, 45),
      );
      expect(wokeAtOf(night, day), DateTime(2026, 12, 15, 6, 45));
    });

    test('none without a night', () {
      expect(wokeAtOf(null, day), isNull);
    });
  });
}
