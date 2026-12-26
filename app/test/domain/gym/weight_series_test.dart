import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/gym_weights.dart';
import 'package:soretoday/domain/gym/weight_series.dart';

void main() {
  test('a regular range reads as lightest, heaviest and step', () {
    final weights = [for (var kg = 2.0; kg <= 40; kg += 2) kg];
    final series = WeightSeries.detect(weights)!;
    expect(series.lightest, 2);
    expect(series.heaviest, 40);
    expect(series.step, 2);
    expect(series.extras, isEmpty);
    expect(series.toList(), weights);
  });

  test('odd weights outside the range are extras', () {
    final weights = <double>[2, 4, 5.5, 6, 7.5, 8, 10];
    final series = WeightSeries.detect(weights)!;
    expect(series.regular, [2, 4, 6, 8, 10]);
    expect(series.extras, [5.5, 7.5]);
    expect(series.toList(), weights);
  });

  test('every stored list comes back exactly', () {
    final lists = <List<double>>[
      GymWeights.usualDumbbells,
      GymWeights.usualKettlebells,
      GymWeights.dumbbellChoicesLb,
      [1, 3, 4, 9, 22.5, 23],
      [12.5, 15, 17.5, 20, 21, 32.5],
    ];
    final random = Random(7);
    for (var i = 0; i < 30; i++) {
      final picked = <double>[
        for (final kg in GymWeights.dumbbellChoices)
          if (random.nextBool()) kg,
      ];
      lists.add(picked);
    }
    for (final list in lists) {
      final sorted = [...list]..sort();
      final series = WeightSeries.detect(list);
      if (series == null) continue;
      expect(series.toList(), sorted, reason: '$list');
    }
  });

  test('no three evenly spaced weights is no series', () {
    expect(WeightSeries.detect([1, 2, 4.5]), isNull);
    expect(WeightSeries.detect([10]), isNull);
    expect(WeightSeries.detect([]), isNull);
  });

  test('pounds kept in kilograms snap back to their stored values', () {
    final weights = GymWeights.dumbbellChoicesLb.sublist(4, 20);
    final series = WeightSeries.detect(weights)!;
    expect(series.extras, isEmpty);
    expect(series.toList(), weights);
    final longer = series.copyWith(heaviest: series.heaviest + 4 * series.step);
    expect(longer.regular.length, weights.length + 4);
  });

  test('edits keep lightest at most heaviest', () {
    const series = WeightSeries(lightest: 2, heaviest: 10, step: 2);
    expect(series.copyWith(lightest: 14).regular, [14]);
    expect(series.copyWith(heaviest: 1).regular, [1]);
    expect(series.copyWith(step: 4).regular, [2, 6, 10]);
    expect(series.copyWith(step: 3).heaviest, 8);
    expect(series.heaviestChoices(9), [2, 4, 6, 8]);
  });

  test('extras join the list once, in order', () {
    const series = WeightSeries(
      lightest: 2,
      heaviest: 6,
      step: 2,
      extras: [5, 4],
    );
    expect(series.toList(), [2, 4, 5, 6]);
  });
}
