import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/baseline.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

final _today = CalendarDay(2026, 12, 13);

/// Days [from]..[to] days before today with a night heart rate each from
/// [rate].
List<WellnessDay> _hearts(
  int from,
  int to,
  double Function(int daysAgo) rate, {
  RestingKind kind = RestingKind.night,
}) => [
  for (var ago = from; ago <= to; ago++)
    WellnessDay(
      day: _today.addDays(-ago),
      nightHr: rate(ago),
      restingKind: kind,
    ),
];

/// Alternating 54 and 56: mean 55, sd about 1.
double _steady(int ago) => ago.isEven ? 54 : 56;

Baseline _hr(List<WellnessDay> days) =>
    baselineOf(BaselineSignal.nightHr, days, _today);

void main() {
  test('fewer than 7 nights: no baseline', () {
    final baseline = _hr(_hearts(1, 6, _steady));
    expect(baseline.state, BaselineState.none);
    expect(baseline.nights, 6);
    expect(baseline.mean, isNull);
    expect(baseline.trend, isNull);
    expect(baseline.normalRange, isNull);
  });

  test('7 to 20 nights: learning, sd at least the learning default', () {
    final baseline = _hr(_hearts(1, 20, _steady));
    expect(baseline.state, BaselineState.learning);
    expect(baseline.nights, 20);
    expect(baseline.mean, closeTo(55, 0.001));
    expect(baseline.sd, 2.5);
  });

  test('21 nights: ready, sd at its floor', () {
    final baseline = _hr(_hearts(1, 21, (_) => 55));
    expect(baseline.state, BaselineState.ready);
    expect(baseline.sd, 1.5);
    expect(baseline.normalRange, (low: 53.5, high: 56.5));
  });

  test('a real spread is kept above the floor', () {
    final baseline = _hr(_hearts(1, 30, (ago) => ago.isEven ? 50 : 60));
    expect(baseline.sd, closeTo(5.085, 0.01));
  });

  test('the window is the 60 days before today, today left out', () {
    final days = [
      ..._hearts(0, 0, (_) => 90),
      ..._hearts(1, 60, _steady),
      ..._hearts(61, 90, (_) => 80),
    ];
    final baseline = _hr(days);
    expect(baseline.nights, 60);
    expect(baseline.mean, closeTo(55, 0.001));
  });

  test('kinds are not mixed: only the kind of today counts', () {
    final days = [
      ..._hearts(0, 0, (_) => 55, kind: RestingKind.store),
      ..._hearts(1, 10, (_) => 60, kind: RestingKind.store),
      ..._hearts(11, 40, _steady),
    ];
    final baseline = _hr(days);
    expect(baseline.kind, 'store');
    expect(baseline.nights, 10);
    expect(baseline.mean, 60);
  });

  test('without a value today, the latest kind counts', () {
    final days = [
      ..._hearts(1, 25, _steady),
      ..._hearts(26, 40, (_) => 70, kind: RestingKind.store),
    ];
    expect(_hr(days).kind, 'night');
    expect(_hr(days).nights, 25);
  });

  test('HRV is on the log scale; its range converts back', () {
    final days = [
      for (var ago = 1; ago <= 21; ago++)
        WellnessDay(day: _today.addDays(-ago), hrv: 50, hrvKind: HrvKind.sdnn),
    ];
    final baseline = baselineOf(BaselineSignal.hrv, days, _today);
    expect(baseline.mean, closeTo(math.log(50), 1e-9));
    expect(baseline.sd, 0.08);
    final range = baseline.normalRange!;
    expect(range.low, closeTo(50 * math.exp(-0.08), 1e-9));
    expect(range.high, closeTo(50 * math.exp(0.08), 1e-9));
  });

  test('HRV of another kind is not part of the baseline', () {
    final days = [
      for (var ago = 0; ago <= 21; ago++)
        WellnessDay(
          day: _today.addDays(-ago),
          hrv: 50,
          hrvKind: ago < 5 ? HrvKind.rmssd : HrvKind.sdnn,
        ),
    ];
    final baseline = baselineOf(BaselineSignal.hrv, days, _today);
    expect(baseline.kind, 'rmssd');
    expect(baseline.nights, 4);
    expect(baseline.state, BaselineState.none);
  });

  test('floors of the other signals', () {
    WellnessDay day(int ago) => WellnessDay(
      day: _today.addDays(-ago),
      respiratoryRate: 14,
      spo2: 97,
      temperature: 0,
      temperatureKind: TemperatureKind.deviation,
    );
    final days = [for (var ago = 1; ago <= 21; ago++) day(ago)];
    final all = baselinesOf(days, _today);
    expect(all[BaselineSignal.respiratoryRate]!.sd, 0.4);
    expect(all[BaselineSignal.spo2]!.sd, 0.5);
    expect(all[BaselineSignal.temperature]!.sd, 0.15);
    expect(all[BaselineSignal.temperature]!.kind, 'deviation');
    expect(all[BaselineSignal.hrv]!.state, BaselineState.none);
  });

  group('trend', () {
    List<WellnessDay> withLastWeek(double rate) => [
      ..._hearts(0, 6, (_) => rate),
      ..._hearts(7, 40, _steady),
    ];

    test('the last 7 days within half an sd: normal', () {
      expect(_hr(withLastWeek(55.5)).trend, Trend.normal);
    });

    test('more than half an sd over the mean: above', () {
      final baseline = _hr(withLastWeek(57));
      expect(baseline.trend, Trend.above);
      expect(BaselineSignal.nightHr.higherIsWorse, isTrue);
    });

    test('more than half an sd under the mean: below', () {
      expect(_hr(withLastWeek(53)).trend, Trend.below);
      expect(BaselineSignal.hrv.higherIsWorse, isFalse);
    });

    test('no values in the last 7 days: no trend', () {
      expect(_hr(_hearts(7, 40, _steady)).trend, isNull);
    });
  });
}
