import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/choices/choice_edit.dart';
import 'package:soretoday/domain/model/slot.dart';

/// The cases the web editor reads too (`fixtures/choice-edits.json`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/choice-edits.json').readAsStringSync(),
  ) as Map<String, Object?>;
  List<ChoiceValue> values(Object? json) => [
    for (final value in json! as List<Object?>)
      ChoiceValue.fromJson(value! as Map<String, Object?>),
  ];

  group('renaming a value of a list', () {
    final scale = ChoiceScale(values: values(shared['values']));
    for (final raw in shared['cases']! as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      final [index, label] = c['rename']! as List<Object?>;
      test(c['name']! as String, () {
        final after = renameChoice(scale, index! as int, label! as String);
        expect([for (final value in after.values) value.toJson()], c['after']);
      });
    }
  });
}
