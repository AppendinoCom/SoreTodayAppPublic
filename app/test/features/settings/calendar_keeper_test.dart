import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/calendar/lifter_calendar.dart';
import 'package:soretoday/features/settings/calendar_keeper.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';

import '../../support/test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<Map<String, Object?>> pumpKeeper(
    WidgetTester tester,
    Locale locale,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: locale,
          supportedLocales: const [Locale('en', 'US'), Locale('en', 'GB')],
          localizationsDelegates: appLocalizationsDelegates,
          home: const CalendarKeeper(child: SizedBox()),
        ),
      ),
    );
    return tester
        .runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return SettingsRepository(db).all();
        })
        .then((value) => value!);
  }

  testWidgets('syncs the offset and the first weekday of the locale', (
    tester,
  ) async {
    final us = await pumpKeeper(tester, const Locale('en', 'US'));
    expect(us[firstWeekdaySetting], DateTime.sunday);
    expect(us[utcOffsetSetting], DateTime.now().timeZoneOffset.inMinutes);

    final gb = await pumpKeeper(tester, const Locale('en', 'GB'));
    expect(gb[firstWeekdaySetting], DateTime.monday);
  });
}
