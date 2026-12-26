import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/features/common/stats/stats_format.dart';
import 'package:soretoday/features/common/stats/stats_widgets.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('a pill is as wide as its label, also in a wide parent', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: Wrap(
            children: [
              FilterPill(label: 'Chest', isSelected: false, onTap: () {}),
              FilterPill(label: 'Back', isSelected: true, onTap: () {}),
            ],
          ),
        ),
      ),
    );
    final chest = tester.getRect(find.byType(FilterPill).first);
    final back = tester.getRect(find.byType(FilterPill).last);
    expect(chest.width, lessThan(200));
    // Both fit on the first line.
    expect(back.top, chest.top);
  });

  test('an estimate is written to one decimal', () {
    expect(formatEstimate(113.75, WeightUnit.kg, 'en'), '113.8 kg');
    expect(formatEstimate(113.33, WeightUnit.kg, 'en'), '113.3 kg');
    expect(formatEstimate(100, WeightUnit.kg, 'en'), '100 kg');
  });

  test('only a day of the last week is told in words', () async {
    await initializeDateFormatting('en');
    final l10n = lookupAppLocalizations(const Locale('en'));
    final now = DateTime(2026, 12, 5, 9);
    expect(recentDay(l10n, DateTime(2026, 12, 5, 7), now), 'Today');
    expect(recentDay(l10n, DateTime(2026, 12, 4, 23), now), 'Yesterday');
    expect(recentDay(l10n, DateTime(2026, 12, 2, 12), now), '3 days ago');
    expect(recentDay(l10n, DateTime(2026, 11, 28, 12), now), isNull);
    expect(relativeDay(l10n, DateTime(2026, 11, 28, 12), now), 'Nov 28');
  });
}
