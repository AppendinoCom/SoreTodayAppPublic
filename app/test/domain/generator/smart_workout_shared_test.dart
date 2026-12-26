import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_smart.dart';
import '../cardio/shared_cases.dart';

/// The cases the API's generator reads too (`fixtures/smart-workout.json`):
/// the app is the reference. With `WRITE_SHARED_CASES` set the expected
/// side of the file is written anew instead.
void main() {
  final shared = sharedFile('smart-workout');
  final isWriting = Platform.environment.containsKey('WRITE_SHARED_CASES');
  final groups = <String, Object? Function(Json shared, Json json)>{
    'cases': smartWorkoutOf,
    'sweep': smartLinesOf,
    'adapted': adaptedDayOf,
  };

  for (final MapEntry(key: name, value: workOut) in groups.entries) {
    group(name, () {
      for (final json in casesOf(shared, name)) {
        test(json['name']! as String, () {
          final actual = asJson(workOut(shared, json));
          if (isWriting) {
            json['expected'] = actual;
          } else {
            expect(actual, json['expected']);
          }
        });
      }
    });
  }

  tearDownAll(() {
    if (!isWriting) return;
    File('../fixtures/smart-workout.json').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(shared)}\n',
    );
  });
}
