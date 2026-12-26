import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/gym_loads.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/sync/sync_scope.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/tips/weight_grid.dart';
import 'package:soretoday/domain/watch/watch_weights.dart';
import 'package:soretoday/domain/workout_sheet/weight_hint.dart';

void main() {
  group('the setting', () {
    test('is automatic unless set', () {
      expect(const AppPrefs().weightStep, SuggestedWeightStep.usual);
      expect(AppPrefs.fromMap(const {}).weightStep, SuggestedWeightStep.usual);
      expect(
        AppPrefs.fromMap(const {AppPrefs.keyWeightStep: 'nonsense'}).weightStep,
        SuggestedWeightStep.usual,
      );
    });

    test('is stored and read back by its name', () {
      final prefs = const AppPrefs().withChanges({
        AppPrefs.keyWeightStep: SuggestedWeightStep.whole.name,
      });

      expect(prefs.weightStep, SuggestedWeightStep.whole);
      expect(prefs.toMap()[AppPrefs.keyWeightStep], 'whole');
    });

    test('follows the lifter to each device', () {
      expect(
        isSyncedRow(SyncCollection.settings, AppPrefs.keyWeightStep, const {}),
        isTrue,
      );
    });
  });

  group('the weight a set extension carries over', () {
    test('lands on whole kilos with that step', () {
      expect(carriedShown(13.1, WeightUnit.kg, SuggestedWeightStep.whole), 13);
      expect(
        carriedShown(13.1, WeightUnit.kg, SuggestedWeightStep.usual),
        12.5,
      );
    });
  });

  group('the watch crown', () {
    test('turns in the step the lifter picked', () {
      final weights = wheelWeights(
        const WeightGrid(WeightUnit.kg, choice: SuggestedWeightStep.whole),
        [18],
      );

      expect(weights, containsAll([16.0, 17.0, 18.0, 19.0, 20.0]));
      expect(weights, isNot(contains(17.5)));
    });

    test('still turns through the weights the gym lists', () {
      final weights = wheelWeights(
        WeightGrid(
          WeightUnit.kg,
          steps: ListedWeights([15, 17.5, 20]),
          choice: SuggestedWeightStep.whole,
        ),
        [17.5],
      );

      expect(weights, [15, 17.5, 20]);
    });
  });
}
