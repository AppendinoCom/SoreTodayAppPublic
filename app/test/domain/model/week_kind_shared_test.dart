import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';

/// The cases the API and the MCP server read too (`fixtures/week-kind.json`):
/// the app is the reference.
final _cases =
    (jsonDecode(File('../fixtures/week-kind.json').readAsStringSync())
            as Map<String, Object?>)['cases']!
        as List;

void main() {
  for (final testCase in _cases) {
    final json = (testCase as Map).cast<String, Object?>();
    final week = (json['week']! as Map).cast<String, Object?>();
    test('$week is ${json['kind']}', () {
      expect(ProgramWeek.fromJson(week).kind.name, json['kind']);
    });
  }
}
