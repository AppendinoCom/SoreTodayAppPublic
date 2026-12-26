import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_week.dart';
import '../cardio/shared_cases.dart';

/// The cases the API's planner reads too (`fixtures/week-planner.json`):
/// the app is the reference.
void main() {
  final shared = sharedFile('week-planner');

  group('the rest of the week', () {
    for (final json in casesOf(shared, 'plans')) {
      test(json['name']! as String, () {
        expect(asJson(plannedWeekOf(json)), json['expected']);
      });
    }
  });

  group('the week after a change', () {
    for (final json in casesOf(shared, 'edits')) {
      test(json['name']! as String, () {
        expect(asJson(editedWeekOf(shared, json)), json['expected']);
      });
    }
  });
}
