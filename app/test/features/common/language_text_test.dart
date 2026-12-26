import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/features/common/formatting.dart';
import 'package:soretoday/features/common/sentence_case.dart';
import 'package:soretoday/features/common/stats/gym_item_labels.dart';
import 'package:soretoday/features/common/stats/stats_format.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import 'package:flutter/widgets.dart' show Locale;

AppLocalizations _texts(String code) => lookupAppLocalizations(Locale(code));

void main() {
  setUpAll(initializeDateFormatting);

  test('a label inside a sentence keeps its capital in German only', () {
    expect(_texts('en').inSentence('Chest'), 'chest');
    expect(_texts('de').inSentence('Brust'), 'Brust');
    expect(_texts('pl').inSentence('Klatka'), 'klatka');
  });

  test('numbers and units are written as the language does', () {
    expect(formatWeight(82.5, WeightUnit.kg, 'en'), '82.5 kg');
    expect(formatWeight(82.5, WeightUnit.kg, 'de'), '82,5 kg');
    expect(formatWeight(82.5, WeightUnit.kg, 'ru'), '82,5 кг');
  });

  test('a typed number may have a comma or a point', () {
    expect(parseNumber('82,5'), 82.5);
    expect(parseNumber('82.5'), 82.5);
  });

  test('a day and a week read as the language writes them', () {
    final day = DateTime(2026, 12, 9, 12);
    expect(weekdayFormat('en').format(day), 'Wednesday 9 Dec');
    expect(weekdayFormat('de').format(day), 'Mittwoch, 9. Dezember');
    final (from, to) = weekFormats('en', inOneMonth: true);
    expect('${from.format(day)}–${to.format(day)}', '9–9 Dec');
    final (first, _) = weekFormats('en', inOneMonth: false);
    expect(first.format(day), '9 Dec');
  });

  test('every item of a gym has a name in every language', () {
    for (final language in AppLanguage.values) {
      final l10n = _texts(language.code);
      for (final item in equipmentCatalogue) {
        expect(
          gymItemLabel(l10n, item.id),
          isNotEmpty,
          reason: '${language.code} ${item.id}',
        );
      }
    }
    // The English names are the catalogue's own.
    for (final item in equipmentCatalogue) {
      expect(gymItemLabel(_texts('en'), item.id), item.name);
    }
  });
}
