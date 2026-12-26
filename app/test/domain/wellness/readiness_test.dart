import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/baseline.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

final _today = CalendarDay(2026, 12, 15);

Baseline _baseline(
  BaselineSignal signal,
  double mean,
  double sd, {
  String? kind,
  BaselineState state = BaselineState.ready,
}) => Baseline(
  signal: signal,
  state: state,
  nights: state == BaselineState.ready ? 40 : 10,
  mean: mean,
  sd: sd,
  kind: kind,
);

/// The baselines of §3.2: ln HRV mean ln 50, sd 0.18; night heart rate
/// mean 55, sd 2.5.
final _baselines = {
  BaselineSignal.hrv: _baseline(
    BaselineSignal.hrv,
    math.log(50),
    0.18,
    kind: 'sdnn',
  ),
  BaselineSignal.nightHr: _baseline(
    BaselineSignal.nightHr,
    55,
    2.5,
    kind: 'night',
  ),
  BaselineSignal.respiratoryRate: _baseline(
    BaselineSignal.respiratoryRate,
    14.2,
    0.6,
  ),
  BaselineSignal.temperature: _baseline(
    BaselineSignal.temperature,
    34.0,
    0.3,
    kind: 'celsius',
  ),
  BaselineSignal.spo2: _baseline(BaselineSignal.spo2, 96.5, 0.8),
};

WellnessDay _day({
  double? hrv,
  double? hr,
  double? breathing,
  double? temperature,
  double? spo2,
}) => WellnessDay(
  day: _today,
  hrv: hrv,
  hrvKind: hrv == null ? null : HrvKind.sdnn,
  nightHr: hr,
  restingKind: hr == null ? null : RestingKind.night,
  respiratoryRate: breathing,
  temperature: temperature,
  temperatureKind: temperature == null ? null : TemperatureKind.celsius,
  spo2: spo2,
);

CheckIn _checkIn(int rested, int soreness, int stress) => CheckIn(
  day: _today,
  rested: rested,
  soreness: soreness,
  stress: stress,
  answeredAt: DateTime.utc(2026, 12, 15, 7),
);

void main() {
  group('the curve', () {
    test('normal 65, one sd better 87, one worse 35, two worse 13', () {
      expect(readinessPoints(0), closeTo(65.1, 0.05));
      expect(readinessPoints(1), closeTo(86.7, 0.05));
      expect(readinessPoints(-1), closeTo(34.9, 0.05));
      expect(readinessPoints(-2), closeTo(13.3, 0.05));
    });

    test('z is held within ±3', () {
      expect(readinessPoints(9), readinessPoints(3));
      expect(readinessPoints(-9), readinessPoints(-3));
    });
  });

  group('the worked examples of §3.2', () {
    Readiness ordinary({CheckIn? checkIn}) => readinessOf(
      day: _day(hrv: 52, hr: 54),
      baselines: _baselines,
      sleepScore: 78,
      sleepMeasured: true,
      checkIn: checkIn,
    )!;

    test('an ordinary day is 74, High', () {
      final r = ordinary();
      expect(r.part(ReadinessPartKind.hrv)!.z, closeTo(0.22, 0.005));
      expect(r.part(ReadinessPartKind.nightHr)!.z, closeTo(0.40, 0.005));
      expect(r.part(ReadinessPartKind.hrv)!.points, closeTo(71.0, 0.05));
      expect(r.part(ReadinessPartKind.nightHr)!.points, closeTo(75.5, 0.05));
      expect(r.score, 74);
      expect(r.band, ReadinessBand.high);
      expect(r.source, ReadinessSource.watch);
      expect(r.bodySignalsOff, isFalse);
    });

    test('run down is 18, Low, with body signals off', () {
      final r = readinessOf(
        day: _day(
          hrv: 34,
          hr: 61,
          breathing: 15.9,
          temperature: 34.7,
          spo2: 96.0,
        ),
        baselines: _baselines,
        sleepScore: 55,
        sleepMeasured: true,
      )!;
      expect(r.part(ReadinessPartKind.hrv)!.z, closeTo(-2.14, 0.005));
      expect(r.part(ReadinessPartKind.nightHr)!.z, closeTo(-2.40, 0.005));
      expect(r.part(ReadinessPartKind.hrv)!.points, closeTo(11.4, 0.05));
      expect(r.part(ReadinessPartKind.nightHr)!.points, closeTo(8.5, 0.05));
      expect(r.weighted, closeTo(26.1, 0.05));
      final off = {for (final w in r.warnings.all) w.signal: w.pointsOff};
      expect(off[WarningSignal.breathing], closeTo(5.3, 0.05));
      expect(off[WarningSignal.temperature], closeTo(3.0, 0.005));
      expect(off[WarningSignal.spo2], 0);
      expect(r.score, 18);
      expect(r.band, ReadinessBand.low);
      expect(r.bodySignalsOff, isTrue);
    });

    test('no HRV is 83, High, on rescaled weights', () {
      final r = readinessOf(
        day: _day(hr: 53),
        baselines: _baselines,
        sleepScore: 82,
        sleepMeasured: true,
      )!;
      expect(r.hasHrv, isFalse);
      expect(r.part(ReadinessPartKind.nightHr)!.points, closeTo(83.5, 0.05));
      final hr = r.part(ReadinessPartKind.nightHr)!;
      expect(r.shareOf(hr), closeTo(0.16 / 0.44, 1e-9));
      expect(r.score, 83);
      expect(r.band, ReadinessBand.high);
    });

    test('very good is 90, High', () {
      final r = readinessOf(
        day: _day(hrv: 63, hr: 52),
        baselines: _baselines,
        sleepScore: 90,
        sleepMeasured: true,
      )!;
      expect(r.part(ReadinessPartKind.hrv)!.points, closeTo(90.3, 0.05));
      expect(r.part(ReadinessPartKind.nightHr)!.points, closeTo(89.3, 0.05));
      expect(r.score, 90);
    });

    test('an ordinary day, feeling good, is 74, High', () {
      final r = ordinary(checkIn: _checkIn(4, 2, 2));
      expect(r.part(ReadinessPartKind.body)!.points, 75);
      expect(r.score, 74);
      expect(r.band, ReadinessBand.high);
      expect(r.source, ReadinessSource.both);
    });

    test('an ordinary day, feeling rough, is 64, Moderate', () {
      final r = ordinary(checkIn: _checkIn(2, 4, 4));
      expect(r.part(ReadinessPartKind.body)!.points, 25);
      expect(r.score, 64);
      expect(r.band, ReadinessBand.moderate);
    });

    test('check-in only is 77, High', () {
      // The logged night of §2.4: asleep 420 of 480 needed → 78.
      final sleep = loggedSleepScore(
        asleep: 420,
        needed: 480,
        quality: 4,
        deviation: 30,
      ).score;
      expect(sleep, 78);
      final r = readinessOf(
        day: null,
        baselines: const {},
        checkIn: _checkIn(4, 2, 2),
        sleepScore: sleep,
      )!;
      expect(r.exact, closeTo((0.28 * 78 + 0.20 * 75) / 0.48, 1e-9));
      expect(r.score, 77);
      expect(r.band, ReadinessBand.high);
      expect(r.source, ReadinessSource.checkIn);
    });

    test('check-in only, after a hard day, is 68, High', () {
      // Yesterday's 128.6 load points add 32 min to the 480 needed.
      final needed = const SleepNeeded(goal: 480, loadPoints: 128.6, debt: 0);
      expect(needed.minutes, 512);
      final sleep = loggedSleepScore(
        asleep: 420,
        needed: needed.minutes,
        quality: 4,
        deviation: 30,
      ).score;
      expect(sleep, 74);
      final r = readinessOf(
        day: null,
        baselines: const {},
        checkIn: _checkIn(4, 2, 2),
        sleepScore: sleep,
        yesterdayStrain: 82,
      )!;
      expect(r.weighted, closeTo(74.42, 0.005));
      expect(r.loadPenalty, 6);
      expect(r.score, 68);
      expect(r.band, ReadinessBand.high);
    });

    test('check-in only, rough, is 41, Moderate', () {
      final r = readinessOf(
        day: null,
        baselines: const {},
        checkIn: _checkIn(2, 4, 3),
        sleepScore: 47,
      )!;
      expect(r.part(ReadinessPartKind.body)!.points, closeTo(33.3, 0.05));
      expect(r.score, 41);
      expect(r.band, ReadinessBand.moderate);
    });
  });

  group('when there is a score', () {
    test('Sleep alone gives none', () {
      expect(
        readinessOf(day: null, baselines: const {}, sleepScore: 80),
        isNull,
      );
    });

    test('a heart value without a baseline gives none', () {
      expect(
        readinessOf(
          day: _day(hrv: 52, hr: 54),
          baselines: const {},
          sleepScore: 78,
        ),
        isNull,
      );
    });

    test('a baseline of another kind is not used', () {
      final day = WellnessDay(day: _today, hrv: 52, hrvKind: HrvKind.rmssd);
      expect(readinessOf(day: day, baselines: _baselines), isNull);
    });

    test('the night heart rate alone gives none', () {
      // A morning with the watch off all night and no check-in: the store
      // still has the day's resting rate, 49 against a normal of 50.6,
      // which alone once made it 82, High.
      final day = WellnessDay(
        day: _today,
        nightHr: 49,
        restingKind: RestingKind.store,
      );
      final baselines = {
        BaselineSignal.nightHr: _baseline(
          BaselineSignal.nightHr,
          50.64,
          2.34,
          kind: RestingKind.store.name,
        ),
      };
      expect(readinessOf(day: day, baselines: baselines), isNull);
      expect(
        readinessOf(day: day, baselines: baselines, yesterdayStrain: 90),
        isNull,
      );
      final withSleep = readinessOf(
        day: day,
        baselines: baselines,
        sleepScore: 60,
      )!;
      expect(withSleep.parts, hasLength(2));
      final withCheckIn = readinessOf(
        day: day,
        baselines: baselines,
        checkIn: _checkIn(3, 3, 3),
      )!;
      expect(withCheckIn.parts, hasLength(2));
    });

    test('a learning baseline gives a score marked learning', () {
      final r = readinessOf(
        day: _day(hr: 54),
        sleepScore: 70,
        baselines: {
          BaselineSignal.nightHr: _baseline(
            BaselineSignal.nightHr,
            55,
            2.5,
            kind: 'night',
            state: BaselineState.learning,
          ),
        },
      )!;
      expect(r.learning, isTrue);
    });

    test('the load penalty only counts without a heart part', () {
      final r = readinessOf(
        day: _day(hr: 54),
        baselines: _baselines,
        checkIn: _checkIn(4, 2, 2),
        yesterdayStrain: 95,
      )!;
      expect(r.loadPenalty, 0);
      expect(loadPenaltyOf(95), 12.5);
      expect(loadPenaltyOf(120), 15);
      expect(loadPenaltyOf(60), 0);
      expect(loadPenaltyOf(null), 0);
    });

    test('the score is held within 1 … 100', () {
      final r = readinessOf(
        day: null,
        baselines: const {},
        checkIn: _checkIn(1, 5, 5),
        sleepScore: 1,
        yesterdayStrain: 100,
      )!;
      expect(r.exact, lessThan(1));
      expect(r.score, 1);
    });
  });

  group('typed heart values', () {
    test('have their own baseline and never mix with measured ones', () {
      final checkIns = [
        for (var ago = 1; ago <= 10; ago++)
          CheckIn(
            day: _today.addDays(-ago),
            rested: 3,
            soreness: 3,
            stress: 3,
            answeredAt: DateTime.utc(2026, 12, 1),
            restingHr: ago.isEven ? 54 : 56,
          ),
      ];
      final typed = typedBaselinesOf(checkIns, _today);
      expect(typed[BaselineSignal.nightHr]!.state, BaselineState.learning);
      expect(typed[BaselineSignal.nightHr]!.kind, typedKind);
      expect(typed[BaselineSignal.hrv]!.exists, isFalse);
      final today = CheckIn(
        day: _today,
        rested: 3,
        soreness: 3,
        stress: 3,
        answeredAt: DateTime.utc(2026, 12, 15),
        restingHr: 55,
      );
      final r = readinessOf(
        day: null,
        baselines: _baselines,
        typed: typed,
        checkIn: today,
      )!;
      final hr = r.part(ReadinessPartKind.nightHr)!;
      expect(hr.source, SignalSource.typed);
      expect(hr.z, closeTo(0, 1e-9));
      expect(r.source, ReadinessSource.checkIn);
    });

    test('a measured value wins over a typed one', () {
      final typed = {
        BaselineSignal.nightHr: _baseline(
          BaselineSignal.nightHr,
          60,
          2.5,
          kind: typedKind,
        ),
      };
      final r = readinessOf(
        day: _day(hr: 54),
        baselines: _baselines,
        typed: typed,
        checkIn: CheckIn(
          day: _today,
          rested: 3,
          soreness: 3,
          stress: 3,
          answeredAt: DateTime.utc(2026, 12, 15),
          restingHr: 70,
        ),
      )!;
      expect(r.part(ReadinessPartKind.nightHr)!.source, SignalSource.measured);
    });
  });

  group('warnings', () {
    test('only take points off, each at its most, 15 together', () {
      final w = warningsOf(
        _day(breathing: 25, temperature: 40, spo2: 80),
        _baselines,
      );
      final off = {for (final x in w.all) x.signal: x.pointsOff};
      expect(off[WarningSignal.breathing], 8);
      expect(off[WarningSignal.temperature], 8);
      expect(off[WarningSignal.spo2], 6);
      expect(w.total, 15);
      final good = warningsOf(
        _day(breathing: 10, temperature: 30, spo2: 100),
        _baselines,
      );
      expect(good.total, 0);
      expect(good.fired, 0);
    });

    test('two warnings with a high night heart rate set the flag', () {
      final r = readinessOf(
        day: _day(hr: 58, breathing: 15.5, temperature: 34.6),
        baselines: _baselines,
        sleepScore: 70,
      )!;
      expect(r.warnings.total, lessThan(8));
      expect(r.warnings.fired, 2);
      expect(r.part(ReadinessPartKind.nightHr)!.z, lessThanOrEqualTo(-1));
      expect(r.bodySignalsOff, isTrue);
    });
  });

  test('bands: 67+ High, 34–66 Moderate, under 34 Low', () {
    expect(readinessBandOf(67), ReadinessBand.high);
    expect(readinessBandOf(66), ReadinessBand.moderate);
    expect(readinessBandOf(34), ReadinessBand.moderate);
    expect(readinessBandOf(33), ReadinessBand.low);
  });
}
