import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/catalogue_item.dart';
import 'package:soretoday/domain/gym/gym_band_edit.dart';
import 'package:soretoday/domain/gym/gym_weights.dart';
import 'package:soretoday/domain/gym/weight_series.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/features/gyms/gym_weights_logic.dart';

import '../../support/shared_sheets.dart';

typedef _Json = Map<String, Object?>;

List<double> _kg(Object? list) => [
  for (final kg in list! as List<Object?>) (kg! as num).toDouble(),
];

double? _one(Object? kg) => (kg as num?)?.toDouble();

GymWeights _withBandEdit(GymWeights weights, _Json edit) {
  final bands = weights.bandList;
  int at(String key) => edit[key]! as int;
  return withBands(weights, switch (edit['do']) {
    'addBand' => addedBand(bands),
    'moveBand' => movedBand(bands, at('from'), at('to')),
    'removeBand' => removedBand(bands, at('index')),
    'sortBands' => sortedByStrength(bands),
    'band' => replacedBand(
      bands,
      at('index'),
      bands[at('index')].copyWith(
        name: () => edit['name'] as String?,
        minKg: () => double.tryParse(edit['from']! as String),
        maxKg: () =>
            double.tryParse(edit['to']! as String) ??
            double.tryParse(edit['from']! as String),
        count: at('count'),
      ),
    ),
    _ => throw ArgumentError(edit['do']),
  });
}

/// The edit of a case, done as the app's sheets do it.
GymWeights _edited(GymWeights weights, _Json edit) {
  WeightKind kind() => WeightKind.values.byName(edit['kind']! as String);
  double kg() => _one(edit['kg'])!;
  switch (edit['do']) {
    case 'toggle':
      return toggledWeight(weights, kind(), kg());
    case 'type':
      return withTypedWeight(weights, kind(), kg());
    case 'count':
      return withKettlebellCount(weights, kg(), edit['count']! as int);
    case 'usual':
      return usualWeights(weights, kind());
    case 'plate':
      return weights.copyWith(
        plates: () => toggledPlate(weights.plates!, kg()),
      );
    case 'stack':
      final next = WeightStack.fromJson({...weights.stack!.toJson(), ...edit});
      return next == null ? weights : weights.copyWith(stack: () => next);
    default:
      return _withBandEdit(weights, edit);
  }
}

/// How a lifter changes the weights of a gym, the same in the app and on
/// the web (`fixtures/gym-weight-edits.json`).
void main() {
  final shared = sharedFixture('gym-weight-edits');

  test('the usual weights and the choices', () {
    final usual = shared['usual']! as _Json;
    expect(GymWeights.usualDumbbells, _kg(usual['dumbbells']));
    expect(GymWeights.usualKettlebells, _kg(usual['kettlebells']));
    final choices = shared['choices']! as _Json;
    for (final kind in [WeightKind.dumbbells, WeightKind.kettlebells]) {
      expect(
        weightChoices(kind, WeightUnit.kg),
        _kg((choices[kind.name]! as _Json)['kg']),
      );
    }
  });

  for (final each in casesOf(shared, 'series')) {
    test('${each['name']}', () {
      final found = WeightSeries.detect(_kg(each['weights']));
      final wanted = each['series'] as _Json?;
      if (wanted == null) return expect(found, isNull);
      expect(found!.lightest, wanted['lightest']);
      expect(found.heaviest, wanted['heaviest']);
      expect(found.step, closeTo(_one(wanted['step'])!, 1e-6));
      expect(found.extras, _kg(wanted['extras']));
      expect(found.toList(), _kg(each['weights'])..sort());
    });
  }

  for (final each in casesOf(shared, 'changes')) {
    test('${each['name']}', () {
      final change = each['change']! as _Json;
      final changed = WeightSeries.detect(_kg(each['weights']))!.copyWith(
        lightest: _one(change['lightest']),
        heaviest: _one(change['heaviest']),
        step: _one(change['step']),
        extras: change['extras'] == null ? null : _kg(change['extras']),
      );
      expect(changed.toList(), _kg(each['after']));
    });
  }

  for (final each in casesOf(shared, 'opening')) {
    test('open ${each['kind']} as ${each['mode']}', () {
      final mode = openingWeightListMode(
        WeightKind.values.byName(each['kind']! as String),
        _kg(each['weights']),
      );
      expect(mode == WeightListMode.range ? 'range' : 'each', each['mode']);
    });
  }

  for (final each in casesOf(shared, 'edits')) {
    test('${each['name']}', () {
      final weights = GymWeights.fromJson(each['weights'] as _Json? ?? {});
      final after = _edited(weights, each['edit']! as _Json);
      expect(after.isUnsaid ? null : after.toJson(), each['after']);
    });
  }

  for (final each in casesOf(shared, 'labels')) {
    test('name every band once', () {
      expect(bandLabels(bandsFromJson(each['bands'])!), each['labels']);
    });
  }
}
