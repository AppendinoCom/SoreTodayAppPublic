import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/wellness/sleep_sessions.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/domain/wellness/wellness_day_builder.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

/// 12 December 2026 plus [hours], local time.
DateTime _at(double hours) =>
    DateTime(2026, 12, 12).add(Duration(minutes: (hours * 60).round()));

final _day = CalendarDay(2026, 12, 13);

/// Last night: asleep 23:00 to 07:00.
final _night = sleepSessions([
  SleepStageSample(
    start: _at(23),
    end: _at(31),
    stage: SleepStage.asleep,
    source: 'watch',
  ),
]);

/// [count] heart rate samples of [bpm] from [from], one every [minutes].
List<HeartRateSample> _rates(
  double from,
  int count,
  double bpm, {
  double minutes = 10,
}) => [
  for (var i = 0; i < count; i++)
    HeartRateSample(_at(from + i * minutes / 60), bpm),
];

WellnessDay _build(WellnessRead read) => wellnessDayOf(_day, read);

void main() {
  test('nothing read: an empty day', () {
    final day = _build(const WellnessRead());
    expect(day.hasData, isFalse);
    expect(day.toJson(), isEmpty);
  });

  test('night heart rate: the mean in the night window', () {
    final day = _build(
      WellnessRead(
        sessions: _night,
        heartRates: [
          ..._rates(23.5, 10, 50),
          // Before the window.
          ..._rates(22, 3, 90),
        ],
        restingRates: [RestingHeartRate(_at(30), 60)],
      ),
    );
    expect(day.nightHr, 50);
    expect(day.restingKind, RestingKind.night);
  });

  test('fewer than 10 night samples: the store resting rate stands in', () {
    final day = _build(
      WellnessRead(
        sessions: _night,
        heartRates: _rates(23.5, 9, 50),
        restingRates: [
          RestingHeartRate(_at(30), 58),
          RestingHeartRate(_at(34), 60),
          // The day before.
          RestingHeartRate(_at(10), 70),
        ],
      ),
    );
    expect(day.nightHr, 59);
    expect(day.restingKind, RestingKind.store);
  });

  test('without a main sleep only the store resting rate is there', () {
    final day = _build(
      WellnessRead(restingRates: [RestingHeartRate(_at(30), 61)]),
    );
    expect(day.sleep, isNull);
    expect(day.nightHr, 61);
    expect(day.restingKind, RestingKind.store);
    expect(day.hasData, isTrue);
  });

  test('values outside the plausible ranges are dropped', () {
    final day = _build(
      WellnessRead(
        sessions: _night,
        heartRates: [..._rates(23.5, 10, 50), ..._rates(24, 5, 150)],
        hrv: [
          HrvSample(_at(25), 40, HrvKind.sdnn),
          HrvSample(_at(26), 300, HrvKind.sdnn),
          HrvSample(_at(27), 4, HrvKind.sdnn),
        ],
        respiratoryRates: [
          HealthReading.at(_at(25), 14),
          HealthReading.at(_at(26), 40),
        ],
        bloodOxygen: [
          HealthReading.at(_at(25), 96),
          HealthReading.at(_at(26), 50),
        ],
      ),
    );
    expect(day.nightHr, 50);
    expect(day.hrv, 40);
    expect(day.hrvKind, HrvKind.sdnn);
    expect(day.respiratoryRate, 14);
    expect(day.spo2, 96);
  });

  test('HRV of the window only, and of one kind', () {
    final day = _build(
      WellnessRead(
        sessions: _night,
        hrv: [
          HrvSample(_at(25), 40, HrvKind.rmssd),
          HrvSample(_at(26), 50, HrvKind.rmssd),
          HrvSample(_at(27), 90, HrvKind.sdnn),
          // After waking.
          HrvSample(_at(33), 20, HrvKind.rmssd),
        ],
      ),
    );
    expect(day.hrv, 45);
    expect(day.hrvKind, HrvKind.rmssd);
  });

  test('without a night window there is no HRV, breathing or SpO₂', () {
    final day = _build(
      WellnessRead(
        hrv: [HrvSample(_at(25), 40, HrvKind.sdnn)],
        respiratoryRates: [HealthReading.at(_at(25), 14)],
      ),
    );
    expect(day.hrv, isNull);
    expect(day.respiratoryRate, isNull);
    expect(day.hasData, isFalse);
  });

  test('temperature keeps its kind', () {
    final day = _build(
      WellnessRead(
        sessions: _night,
        temperatures: [
          TemperatureSample(_at(23), _at(31), 0.4, TemperatureKind.deviation),
        ],
      ),
    );
    expect(day.temperature, 0.4);
    expect(day.temperatureKind, TemperatureKind.deviation);
  });

  group('day heart rate', () {
    test('the waking day before, workouts left out, 30 samples', () {
      final day = _build(
        WellnessRead(
          sessions: _night,
          heartRates: [
            ..._rates(8, 30, 70, minutes: 20),
            // A workout at 18:00.
            ..._rates(18, 10, 150, minutes: 3),
          ],
          workouts: [(start: _at(18), end: _at(19))],
        ),
      );
      expect(day.dayHr, 70);
    });

    test('fewer than 30 samples: none', () {
      final day = _build(
        WellnessRead(
          sessions: _night,
          heartRates: _rates(9, 29, 70, minutes: 20),
        ),
      );
      expect(day.dayHr, isNull);
    });

    test('starts when the night before ended', () {
      final sessions = sleepSessions([
        SleepStageSample(
          start: _at(0),
          end: _at(10),
          stage: SleepStage.asleep,
          source: 'watch',
        ),
        SleepStageSample(
          start: _at(23),
          end: _at(31),
          stage: SleepStage.asleep,
          source: 'watch',
        ),
      ]);
      final day = _build(
        WellnessRead(
          sessions: sessions,
          heartRates: [..._rates(8, 6, 55), ..._rates(11, 30, 72, minutes: 15)],
        ),
      );
      expect(day.dayHr, 72);
    });
  });

  test('steps, energy and VO₂ max of the day', () {
    final day = _build(
      WellnessRead(
        steps: {_day: 8123.6},
        activeEnergy: {_day: 512.3},
        vo2Max: [
          HealthReading.at(_at(30), 47),
          HealthReading.at(_at(35), 48),
          HealthReading.at(_at(10), 45),
        ],
      ),
    );
    expect(day.steps, 8124);
    expect(day.activeEnergy, 512.3);
    expect(day.vo2max, 48);
    expect(day.hasData, isTrue);
  });

  test('naps in minutes, the main sleep kept apart', () {
    final day = _build(
      WellnessRead(
        sessions: sleepSessions([
          for (final (from, to) in [(23.0, 31.0), (38.0, 38.5)])
            SleepStageSample(
              start: _at(from),
              end: _at(to),
              stage: SleepStage.asleep,
              source: 'watch',
            ),
        ]),
      ),
    );
    expect(day.sleep!.asleepMinutes, 480);
    expect(day.naps, 30);
  });
}
