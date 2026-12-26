import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/health/health_body.dart';
import 'package:soretoday/domain/health/health_body_summary.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

HealthBodySample _s(
  String id,
  DateTime at,
  double value, {
  HealthBodyMetric metric = HealthBodyMetric.weight,
}) => HealthBodySample(sampleId: id, metric: metric, at: at, value: value);

/// A reading every [every] days from [from], [count] of them, around [kg].
List<HealthBodySample> _scale(
  DateTime from,
  int count,
  double kg, {
  int every = 2,
  double perDay = 0,
  String prefix = 'w',
}) => [
  for (var i = 0; i < count; i++)
    _s(
      '$prefix$i',
      from.add(Duration(days: i * every)),
      kg + perDay * i * every + (i.isEven ? 0.3 : -0.3),
    ),
];

void main() {
  final start = DateTime(2026, 8, 1, 7);

  // A lifter's card read "82.5 kg · +45.1 kg": 82.5 − 45.1 = 37.4 kg is
  // 82.5 lb, a weight typed in the wrong unit.
  test('a weight in the wrong unit among usual ones is left out', () {
    final samples = [
      ..._scale(start, 10, 82.5),
      _s('lb', start.add(const Duration(days: 9, hours: 2)), 37.42),
    ];
    expect(outlierIds(samples, HealthBodyMetric.weight), {'lb'});
    final weights = mergedWeighIns(const [], samples);
    expect(weights.map((w) => w.kilograms), everyElement(greaterThan(80)));
  });

  test('another person on the scale twice in a row is left out', () {
    final samples = [
      ..._scale(start, 12, 82),
      _s('kid1', start.add(const Duration(days: 11, hours: 3)), 31),
      _s('kid2', start.add(const Duration(days: 11, hours: 4)), 31.2),
    ];
    expect(outlierIds(samples, HealthBodyMetric.weight), {'kid1', 'kid2'});
  });

  test('a steady loss and a heavy week are kept', () {
    final samples = [
      ..._scale(start, 30, 95, perDay: -0.15),
      _s('heavy', start.add(const Duration(days: 30, hours: 3)), 92.5),
    ];
    expect(outlierIds(samples, HealthBodyMetric.weight), isEmpty);
  });

  test('a lone reading with too few neighbours is kept', () {
    final samples = [
      _s('a', DateTime(2015, 7, 21, 7), 70),
      _s('b', DateTime(2026, 10, 5, 7), 82.5),
      _s('c', DateTime(2026, 10, 6, 7), 82.3),
    ];
    expect(outlierIds(samples, HealthBodyMetric.weight), isEmpty);
  });

  test('body fat far off its neighbours is left out', () {
    final fat = [
      for (var i = 0; i < 8; i++)
        _s(
          'f$i',
          start.add(Duration(days: i * 3)),
          17 + (i.isEven ? 1 : -1),
          metric: HealthBodyMetric.bodyFat,
        ),
      _s(
        'odd',
        start.add(const Duration(days: 10)),
        41,
        metric: HealthBodyMetric.bodyFat,
      ),
    ];
    expect(outlierIds(fat, HealthBodyMetric.bodyFat), {'odd'});
    expect(
      mergedBodyFat(const [], fat).map((v) => v.value),
      everyElement(lessThan(20)),
    );
  });

  test('when the first reading of a day is an outlier, the next counts', () {
    final day = start.add(const Duration(days: 9));
    final samples = [
      ..._scale(start, 9, 82),
      _s('kid', day.add(const Duration(hours: -1)), 30),
      _s('me', day.add(const Duration(hours: 1)), 82.1),
    ];
    final first = firstOfEachDay(samples, HealthBodyMetric.weight);
    expect(first[CalendarDay.of(day)]!.sampleId, 'me');
  });

  test('the summary gives counts, days and left-out readings only', () {
    final samples = [
      ..._scale(start, 10, 82.5),
      _s('lb', start.add(const Duration(days: 9, hours: 2)), 37.42),
      _s('fat', DateTime(2015, 7, 21, 7), 12, metric: HealthBodyMetric.bodyFat),
    ];
    final summary = summarizeBodySamples(samples);
    final weight = summary[HealthBodyMetric.weight]!;
    expect(weight.count, 11);
    expect(weight.leftOut, 1);
    expect(weight.first, CalendarDay(2026, 8, 1));
    expect(weight.last, CalendarDay(2026, 8, 19));
    expect(summary[HealthBodyMetric.bodyFat]!.count, 1);
    expect(summary[HealthBodyMetric.leanMass]!.count, 0);
    expect(summary[HealthBodyMetric.leanMass]!.last, isNull);
  });
}
