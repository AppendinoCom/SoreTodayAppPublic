import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/plan/day_range.dart';

/// The cases the API and the web read too (`fixtures/plan-cycle.json`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/plan-cycle.json').readAsStringSync(),
  ) as Map<String, Object?>;
  for (final entry in shared['cases']! as List<Object?>) {
    final each = entry! as Map<String, Object?>;
    test(each['name']! as String, () {
      final program = Program.fromJson(
        each['program']! as Map<String, Object?>,
      );
      expect(cycleDaysOf(program), each['cycle_days']);
    });
  }
}
