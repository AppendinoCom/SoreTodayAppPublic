import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/biological_age.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

final _today = CalendarDay(2026, 12, 15);

double _years(BiologicalAge age, AgeFactorKind kind) =>
    age.factors.firstWhere((f) => f.kind == kind).years;

void main() {
  group('the worked examples of part 9', () {
    test('fit lifter: −3.67 → 34.3', () {
      final age = biologicalAgeOf(
        const AgeHabits(
          age: 38,
          sleepHours: 7.4,
          sleepNights: 30,
          nightHr: 56,
          heartDays: 30,
          hrv: 50,
          hrvDays: 30,
          minutesPerWeek: 260,
          liftingDaysPerWeek: 4,
          stress: 2.4,
          checkIns: 30,
        ),
      );
      expect(_years(age, AgeFactorKind.sleep), -0.6);
      expect(_years(age, AgeFactorKind.nightHr), -0.9);
      expect(_years(age, AgeFactorKind.hrv), 0.13);
      expect(_years(age, AgeFactorKind.activity), -1.5);
      expect(_years(age, AgeFactorKind.strength), -1.0);
      expect(_years(age, AgeFactorKind.stress), 0.2);
      expect(age.years, closeTo(-3.67, 1e-9));
      expect(age.estimate, 34.3);
      // Biggest first, as on the page.
      expect(age.factors.first.kind, AgeFactorKind.activity);
      expect(age.leftOut, isEmpty);
    });

    test('run down: 5.89 → 50.9', () {
      final age = biologicalAgeOf(
        const AgeHabits(
          age: 45,
          sleepHours: 6.2,
          sleepNights: 28,
          nightHr: 68,
          heartDays: 28,
          hrv: 31,
          hrvDays: 28,
          minutesPerWeek: 60,
          liftingDaysPerWeek: 0,
          stress: 4.1,
          checkIns: 22,
        ),
      );
      expect(_years(age, AgeFactorKind.sleep), 0.96);
      expect(_years(age, AgeFactorKind.nightHr), 0.9);
      expect(_years(age, AgeFactorKind.hrv), 1.04);
      expect(_years(age, AgeFactorKind.activity), 1.5);
      expect(_years(age, AgeFactorKind.strength), 0.5);
      expect(_years(age, AgeFactorKind.stress), 1.0);
      expect(age.years, closeTo(5.9, 1e-9));
      expect(age.estimate, 50.9);
    });

    test('no wearable, no check-in: too little data', () {
      final age = biologicalAgeOf(
        const AgeHabits(age: 30, minutesPerWeek: 200, liftingDaysPerWeek: 3),
      );
      expect(age.estimate, isNull);
      expect(age.missing, AgeMissing.sleep);
      expect(
        [for (final f in age.factors) (f.kind, f.years)],
        [(AgeFactorKind.activity, -1.5), (AgeFactorKind.strength, -1.0)],
      );
      expect(age.leftOut, [
        AgeFactorKind.sleep,
        AgeFactorKind.nightHr,
        AgeFactorKind.hrv,
        AgeFactorKind.stress,
      ]);
    });
  });

  group('factors', () {
    test('sleep: short, long and in range', () {
      expect(sleepYears(6), closeTo(1.2, 1e-9));
      expect(sleepYears(10), closeTo(0.8, 1e-9));
      expect(sleepYears(7), -0.6);
      expect(sleepYears(9), -0.6);
    });

    test('resting heart rate is held within −3 … +4', () {
      expect(heartRateYears(30), -3);
      expect(heartRateYears(100), 4);
    });

    test('HRV is held within ±3 against the curve for age', () {
      expect(expectedHrv(20), 62);
      expect(hrvYears(200, 30), -3);
      expect(hrvYears(0, 20), 3);
    });

    test('activity and strength steps', () {
      expect(
        [
          for (final m in [300.0, 150.0, 75.0, 74.0]) activityYears(m),
        ],
        [-2.5, -1.5, 0.0, 1.5],
      );
      expect(
        [
          for (final d in [2.0, 1.5, 1.0, 0.5, 0.0]) strengthYears(d),
        ],
        [-1.0, -0.3, -0.3, 0.5, 0.5],
      );
    });

    test('stress steps', () {
      expect(
        [
          for (final s in [4.0, 2.1, 2.0]) stressYears(s),
        ],
        [1.0, 0.2, -0.5],
      );
    });

    test('the sum is held within ±12', () {
      final age = biologicalAgeOf(
        const AgeHabits(
          age: 40,
          sleepHours: 2,
          sleepNights: 30,
          nightHr: 100,
          hrv: 5,
          minutesPerWeek: 0,
          liftingDaysPerWeek: 0,
          stress: 5,
        ),
      );
      expect(age.years, 12);
      expect(age.estimate, 52);
    });

    test('without a birth year: no estimate and no HRV factor', () {
      final age = biologicalAgeOf(
        const AgeHabits(
          sleepHours: 7.5,
          sleepNights: 30,
          hrv: 50,
          minutesPerWeek: 0,
          liftingDaysPerWeek: 0,
        ),
      );
      expect(age.missing, AgeMissing.birthYear);
      expect(age.estimate, isNull);
      expect(age.leftOut, contains(AgeFactorKind.hrv));
    });

    test('six nights are too few, seven enough', () {
      AgeHabits habits(int nights) => AgeHabits(
        age: 40,
        sleepHours: 8,
        sleepNights: nights,
        minutesPerWeek: 0,
        liftingDaysPerWeek: 0,
      );
      expect(biologicalAgeOf(habits(6)).missing, AgeMissing.sleep);
      expect(biologicalAgeOf(habits(7)).estimate, isNotNull);
    });
  });

  group('habits from the data', () {
    NightSleep night(CalendarDay day, int asleep) => NightSleep(
      start: day.at(0, 0),
      end: day.at(7, 0),
      asleepFrom: day.at(0, 0),
      asleepTo: day.at(7, 0),
      asleepMinutes: asleep,
      inBedMinutes: asleep,
      awakeMinutes: 0,
      awakenings: 0,
      hasStages: false,
    );

    test(
      '30 days of nights and heart, 14 of training, typed as a fallback',
      () {
        final days = {
          for (var back = 0; back < 40; back++)
            _today.addDays(-back): WellnessDay(
              day: _today.addDays(-back),
              sleep: night(_today.addDays(-back), back.isEven ? 420 : 480),
              nightHr: back < 20 ? 56 : null,
              restingKind: RestingKind.night,
            ),
        };
        final checkIns = {
          for (var back = 0; back < 30; back++)
            _today.addDays(-back): CheckIn(
              day: _today.addDays(-back),
              soreness: 2,
              rested: 3,
              stress: back < 10 ? 4 : 2,
              answeredAt: _today.addDays(-back).at(8, 0),
              restingHr: 62,
            ),
        };
        final habits = ageHabitsOf(
          sleep: SleepInputs(
            days: days,
            checkIns: checkIns,
            loadPoints: (_) => 0,
            goal: 480,
          ),
          on: _today,
          birthYear: 1988,
          // An hour every other day, lifting on each of them.
          trainingMinutes: (day) => day.day.isEven ? 60 : 0,
          lifted: (day) => day.day.isEven,
        );
        expect(habits.age, 38);
        expect((habits.sleepNights, habits.sleepHours), (30, 7.5));
        // 20 watch days of 56, then 10 typed of 62.
        expect(habits.heartDays, 30);
        expect(habits.nightHr, closeTo(58, 1e-9));
        expect(habits.stress, closeTo(2 + 2 / 3, 1e-9));
        expect(habits.hrv, isNull);
        // Dec 2 to Dec 15: 7 even days.
        expect(habits.minutesPerWeek, 210);
        expect(habits.liftingDaysPerWeek, 3.5);
      },
    );
  });
}
