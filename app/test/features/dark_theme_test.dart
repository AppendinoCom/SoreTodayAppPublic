import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/today/hero_frame.dart';

import '../support/app_harness.dart';
import '../support/test_database.dart';
import '../support/workouts_nav.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  testWidgets('the screens lay out in the dark theme', (tester) async {
    await seedFixture(db);
    final settings = SettingsRepository(db);
    await settings.put(AppPrefs.keyThemeMode, AppThemeMode.dark.name);
    await pumpApp(tester, db);

    expect(textIn<HeroFrame>('Continue workout'), findsOneWidget);
    expect(find.textContaining('2 exercises'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(HeroFrame))).brightness,
      Brightness.dark,
    );

    await openProgramPage(tester);
    expect(find.text('Weeks'), findsOneWidget);
    await tester.ensureVisible(find.text('Day 2: B'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Day 2: B'));
    await tester.pumpAndSettle();
    expect(find.text('Planned'), findsOneWidget);
    expect(find.text('WORKING SETS'), findsOneWidget);
    expect(find.text('Start workout'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Pause program'), findsOneWidget);
    expect(find.text('Restart cycle 2'), findsOneWidget);
    await tester.tap(find.text('Programs'));
    await tester.pumpAndSettle();
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('4 workouts'), findsOneWidget);
  });
}
