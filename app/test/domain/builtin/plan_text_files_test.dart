import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_language.dart';

/// The fields of a plan that are read by the lifter.
const _shown = {
  'name', 'description', 'shortDescription', 'summary', //
  'note', 'restNote', 'label', 'reps', 'en',
};

/// Every text of [json] a lifter reads, by paragraph; numbers alone need no
/// translation.
Iterable<String> _textsOf(Object? json, [String? field]) => switch (json) {
  final List<Object?> list => list.expand((each) => _textsOf(each, field)),
  final Map<String, Object?> map => map.entries.expand(
    (entry) => _textsOf(entry.value, field == 'dayNames' ? 'name' : entry.key),
  ),
  final String text when _shown.contains(field) =>
    text.split('\n\n').where((each) => RegExp('[A-Za-z]').hasMatch(each)),
  _ => const [],
};

void main() {
  final plans = {
    for (final folder in ['assets/programs', 'assets/templates'])
      for (final file in Directory(folder).listSync().whereType<File>())
        if (file.path.endsWith('.json'))
          ..._textsOf(jsonDecode(file.readAsStringSync())),
  };

  for (final language in AppLanguage.values) {
    if (language == AppLanguage.en) continue;
    test('every text of the public plans is in ${language.code}', () {
      final file = File('assets/plan_texts/${language.code}.json');
      final texts = (jsonDecode(file.readAsStringSync()) as Map)
          .cast<String, String>();
      expect(plans.difference(texts.keys.toSet()), isEmpty);
      expect(texts.values.where((text) => text.trim().isEmpty), isEmpty);
    });
  }
}
