import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';

import 'shared_cases.dart';

void main() {
  for (final c in casesOf(sharedFile('cardio-prefs'), 'cases')) {
    test('${c['name']}, ${c['goal']}', () {
      final prefs = CardioPrefs.fromJson(
        c['json'],
        goal: TrainingGoal.values.byName(c['goal']! as String),
      );
      expect(asJson(prefs.toJson()), c['stored']);
      expect(prefs.plansCardio, c['plans_cardio']);
      expect(prefs.favourite?.id, c['favourite']);
    });
  }
}
