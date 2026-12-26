import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_week_log.dart';
import '../cardio/shared_cases.dart';

/// The cases the API's planner reads too (`fixtures/week-progress.json`):
/// the app is the reference.
void main() {
  final shared = sharedFile('week-progress');
  final groups = <String, Object? Function(Json shared, Json json)>{
    'weeks': weekProgressOf,
    'candidates': programCandidatesOf,
    'routine_weeks': routineWeekOf,
    'proposals': proposalsOf,
    'lighter': lighterOf,
  };

  for (final MapEntry(key: name, value: workOut) in groups.entries) {
    group(name, () {
      for (final json in casesOf(shared, name)) {
        test(json['name']! as String, () {
          expect(asJson(workOut(shared, json)), json['expected']);
        });
      }
    });
  }
}
