import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/bands/band_scale.dart';
import 'package:soretoday/domain/choices/choice_presets.dart';
import 'package:soretoday/domain/gym/gym_weights.dart';
import 'package:soretoday/domain/model/choice_scale.dart';

import '../../support/shared_sheets.dart';

/// The cases the web's plan editor reads too (`fixtures/choice-lists.json`).
void main() {
  final shared = sharedFixture('choice-lists');
  Map<String, Object?> json(Object? value) => value! as Map<String, Object?>;
  ChoiceScale scale(Object? value) => ChoiceScale.fromJson(json(value));

  test('the built-in lists and those of the gym start with plain colours', () {
    for (final kind in BuiltInScale.values) {
      expect(
        builtInScale(kind).toJson(),
        json(shared['builtIn'])[kind.name],
        reason: kind.name,
      );
    }
    for (final role in [BandRole.assistance, BandRole.resistance]) {
      expect(
        gymBandScale(role).toJson(),
        json(shared['gymBands'])[role.name],
        reason: role.name,
      );
    }
  });

  for (final each in casesOf(shared, 'atGym')) {
    test(each['name']! as String, () {
      final weights = GymWeights.fromJson({'bands': each['bands']});
      final atGym = resolveChoices(scale(each['list']), weights);
      expect(atGym.toJson(), each['then']);
    });
  }

  for (final each in casesOf(shared, 'saved')) {
    test(each['name']! as String, () {
      final save = json(each['save']);
      final saved = withSavedScale(
        savedScalesOf(each['before']),
        scale(save['list']),
        save['as']! as String,
      );
      expect(savedScalesJson(saved), each['then']);
    });
  }
}
