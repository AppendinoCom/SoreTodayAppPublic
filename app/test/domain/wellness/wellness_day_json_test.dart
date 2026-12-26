import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

final _day = CalendarDay(2026, 12, 13);

final _full = WellnessDay(
  day: _day,
  sleep: NightSleep(
    start: DateTime.utc(2026, 12, 12, 22, 10),
    end: DateTime.utc(2026, 12, 13, 6, 40),
    asleepFrom: DateTime.utc(2026, 12, 12, 22, 25),
    asleepTo: DateTime.utc(2026, 12, 13, 6, 30),
    asleepMinutes: 432,
    inBedMinutes: 510,
    awakeMinutes: 78,
    awakenings: 2,
    hasStages: true,
    deepMinutes: 62,
    remMinutes: 95,
    lightMinutes: 275,
    source: 'com.apple.health.watch',
  ),
  naps: 20,
  hrv: 52.345,
  hrvKind: HrvKind.sdnn,
  nightHr: 54.5,
  restingKind: RestingKind.night,
  dayHr: 72,
  respiratoryRate: 14.2,
  spo2: 96.5,
  temperature: 0.3,
  temperatureKind: TemperatureKind.deviation,
  steps: 8123,
  activeEnergy: 512.4,
  vo2max: 47.25,
);

void main() {
  test('a day goes to JSON and back', () {
    final json = jsonDecode(jsonEncode(_full.toJson())) as Map<String, Object?>;
    final back = WellnessDay.fromJson(_day, json);
    expect(jsonEncode(back.toJson()), jsonEncode(_full.toJson()));
    expect(back.sleep!.asleepFrom, _full.sleep!.asleepFrom);
    expect(back.hrvKind, HrvKind.sdnn);
    expect(back.restingKind, RestingKind.night);
    expect(back.temperatureKind, TemperatureKind.deviation);
  });

  test('keys are camelCase and values rounded', () {
    final json = _full.toJson();
    expect(json.keys, containsAll(['hrvKind', 'nightHr', 'activeEnergy']));
    expect(json['hrv'], 52.35);
    expect(json['activeEnergy'], 512);
    expect(json['vo2max'], 47.3);
    expect((json['sleep']! as Map)['asleepMinutes'], 432);
  });

  test('missing keys read as nothing', () {
    final day = WellnessDay.fromJson(_day, const {'steps': 4000});
    expect(day.steps, 4000);
    expect(day.sleep, isNull);
    expect(day.hrv, isNull);
    expect(day.toJson(), {'steps': 4000});
  });

  test('unknown keys and wrong types are tolerated', () {
    final day = WellnessDay.fromJson(_day, const {
      'scores': {'algorithm': 1, 'readiness': 74},
      'futureSignal': [1, 2],
      'hrv': '52',
      'nightHr': 55,
      'restingKind': 'somethingNew',
      'sleep': {'start': 'not a time'},
    });
    expect(day.hrv, isNull);
    expect(day.nightHr, 55);
    expect(day.restingKind, isNull);
    expect(day.sleep, isNull);
  });

  test('a kind without its value is dropped', () {
    final day = WellnessDay.fromJson(_day, const {'hrvKind': 'sdnn'});
    expect(day.hrvKind, isNull);
    expect(day.toJson(), isEmpty);
  });
}
