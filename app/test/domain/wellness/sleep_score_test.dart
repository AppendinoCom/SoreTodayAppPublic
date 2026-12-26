import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/logged_sleep.dart';
import 'package:soretoday/domain/wellness/sleep_bedtime.dart';
import 'package:soretoday/domain/wellness/sleep_need.dart';
import 'package:soretoday/domain/wellness/sleep_score.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

NightSleep _night({
  required int asleep,
  required int inBed,
  required int awakenings,
  int? deep,
  int? rem,
}) {
  final start = DateTime.utc(2026, 12, 15, 22, 30);
  return NightSleep(
    start: start,
    end: start.add(Duration(minutes: inBed)),
    asleepFrom: start,
    asleepTo: start.add(Duration(minutes: inBed)),
    asleepMinutes: asleep,
    inBedMinutes: inBed,
    awakeMinutes: inBed - asleep,
    awakenings: awakenings,
    hasStages: deep != null,
    deepMinutes: deep,
    remMinutes: rem,
  );
}

List<double> _points(SleepScore score) => [
  for (final part in score.parts) part.points,
];

void main() {
  group('the worked examples of §2.4', () {
    test('a good night scores 87', () {
      final score = measuredSleepScore(
        night: _night(
          asleep: 432,
          inBed: 470,
          awakenings: 2,
          deep: 62,
          rem: 95,
        ),
        needed: 480,
        age: 38,
        dayHr: 72,
        nightHr: 56,
        bedtimeDeviation: 20,
      );
      final expected = [80, 84.6, 85, 87.3, 99, 100, 83.3];
      final points = _points(score);
      for (var i = 0; i < expected.length; i++) {
        expect(points[i], closeTo(expected[i], 0.06));
      }
      expect(score.score, 87);
      expect(score.band, SleepBand.great);
      expect(score.missing, isEmpty);
    });

    test('a short, broken night scores 41', () {
      final score = measuredSleepScore(
        night: _night(
          asleep: 330,
          inBed: 400,
          awakenings: 4,
          deep: 35,
          rem: 55,
        ),
        needed: 510,
        age: 38,
        dayHr: 70,
        nightHr: 62,
        bedtimeDeviation: 95,
      );
      final expected = [29.4, 37.5, 55, 46.4, 53.9, 64.3, 20.8];
      final points = _points(score);
      for (var i = 0; i < expected.length; i++) {
        expect(points[i], closeTo(expected[i], 0.06));
      }
      expect(score.score, 41);
      expect(score.band, SleepBand.poor);
    });

    test('no stages, no day heart rate and first nights: 91', () {
      final score = measuredSleepScore(
        night: _night(asleep: 450, inBed: 480, awakenings: 1),
        needed: 480,
        age: null,
        dayHr: null,
        nightHr: 55,
        bedtimeDeviation: null,
      );
      expect(_points(score), [closeTo(87.5, 0.01), closeTo(93.75, 0.01), 100]);
      final weights = [for (final part in score.parts) part.weight];
      expect(weights.reduce((a, b) => a + b), closeTo(100, 1e-9));
      expect(score.score, 91);
      expect(score.missing, {
        SleepPart.deep: SleepPartMissing.noStages,
        SleepPart.rem: SleepPartMissing.noStages,
        SleepPart.heartRateDip: SleepPartMissing.noDayHeartRate,
        SleepPart.bedtime: SleepPartMissing.fewNights,
      });
    });

    test('a logged night scores 78', () {
      final score = loggedSleepScore(
        asleep: 420,
        needed: 480,
        quality: 4,
        deviation: 30,
      );
      expect(score.time, closeTo(0.808, 0.0005));
      expect(score.quality, 0.75);
      expect(score.bedtime, 0.75);
      expect(score.score, 78);
    });

    test('a logged night of the first nights scores 57', () {
      final score = loggedSleepScore(
        asleep: 360,
        needed: 480,
        quality: 2,
        deviation: null,
      );
      expect(score.time, closeTo(0.631, 0.0005));
      expect(score.quality, 0.25);
      expect(score.bedtime, 0.8);
      expect(score.bedtimeKnown, isFalse);
      expect(score.score, 57);
    });

    test('sleep needed after short nights is 554 min', () {
      final bank = sleepBankOf([390, 390, 390, 480, 480, 480, 480], 480);
      expect(bank.balance, closeTo(-229.5, 1e-9));
      final needed = SleepNeeded(goal: 480, loadPoints: 66, debt: bank.debt);
      expect(needed.debtExtra, closeTo(57.4, 0.05));
      expect(needed.strainExtra, 16.5);
      expect(needed.minutes, 554);
    });

    test('sleep needed with a gap is 567 min', () {
      final bank = sleepBankOf([360, null, 400, 420, 480, 500, 450], 480);
      expect(bank.balance, closeTo(-207, 1e-9));
      expect(bank.nights[1], isNull);
      final needed = SleepNeeded(goal: 480, loadPoints: 140, debt: bank.debt);
      expect(needed.debtExtra, closeTo(51.8, 0.05));
      expect(needed.strainExtra, 35);
      expect(needed.minutes, 567);
    });
  });

  group('the parts', () {
    test('continuity loses 15 a further awakening, never under 10', () {
      expect(continuityPoints(0), 100);
      expect(continuityPoints(1), 100);
      expect(continuityPoints(3), 70);
      expect(continuityPoints(20), 10);
    });

    test('the deep target falls with age', () {
      expect(deepTargetShare(25), 0.16);
      expect(deepTargetShare(50), closeTo(0.13, 1e-9));
      expect(deepTargetShare(80), closeTo(0.10, 1e-9));
      expect(deepTargetShare(null), 0.13);
    });

    test('bedtime points reach 0 two hours off', () {
      expect(bedtimePoints(0), 100);
      expect(bedtimePoints(120), 0);
      expect(bedtimePoints(300), 0);
    });

    test('a dip needs both heart rates', () {
      expect(heartRateDip(null, 56), isNull);
      expect(heartRateDip(72, null), isNull);
      expect(heartRateDip(80, 60), 0.25);
    });

    test('the bands', () {
      expect(sleepBandOf(85), SleepBand.great);
      expect(sleepBandOf(84), SleepBand.good);
      expect(sleepBandOf(70), SleepBand.good);
      expect(sleepBandOf(69), SleepBand.fair);
      expect(sleepBandOf(50), SleepBand.fair);
      expect(sleepBandOf(49), SleepBand.poor);
    });
  });

  group('bedtime consistency', () {
    test('the usual bedtime is the mean on the clock face', () {
      expect(usualBedtime([23 * 60 + 50, 10, 0]), 0);
      expect(usualBedtime([22 * 60, 23 * 60, 24 * 60 - 60]), 22 * 60 + 40);
    });

    test('it needs three nights', () {
      expect(usualBedtime([23 * 60, 23 * 60]), isNull);
    });

    test('the deviation goes the shortest way round', () {
      expect(clockDeviation(23 * 60 + 50, 10), 20);
      expect(clockDeviation(10, 23 * 60 + 50), 20);
      expect(clockDeviation(22 * 60, 23 * 60 + 30), 90);
    });
  });

  group('sleep needed', () {
    test('training adds at most 45 min and debt at most 60', () {
      const needed = SleepNeeded(goal: 480, loadPoints: 400, debt: 1000);
      expect(needed.strainExtra, 45);
      expect(needed.debtExtra, 60);
      expect(needed.minutes, 570);
    });

    test('a balance above the goal is no debt', () {
      final bank = sleepBankOf([540, 540], 480);
      expect(bank.balance, closeTo(111, 1e-9));
      expect(bank.debt, 0);
    });
  });

  group('a logged night', () {
    test('is held within 0 … 16 hours', () {
      expect(loggedAsleep(-5), 0);
      expect(loggedAsleep(20 * 60), 16 * 60);
    });

    test('sleeping past the need adds nothing', () {
      final score = loggedSleepScore(
        asleep: 600,
        needed: 480,
        quality: 5,
        deviation: 0,
      );
      expect(score.score, 100);
    });

    test('is never under 1', () {
      final score = loggedSleepScore(
        asleep: 0,
        needed: 480,
        quality: 1,
        deviation: 240,
      );
      expect(score.score, 1);
    });
  });
}
