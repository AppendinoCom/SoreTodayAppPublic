import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../week_plan/week_harness.dart';

const _switch = Key('settings_track_effort');

Future<AppPrefs> _prefs(AppDatabase db) async =>
    AppPrefs.fromMap(await SettingsRepository(db).all());

/// One switch in Settings turns effort tracking off; the effort scale it
/// would be shown in goes with it.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('effort is tracked until turned off, and the scale goes '
      'with it', (tester) async {
    await pumpWeekApp(tester, db, reminders: FakeReminders());
    await tester.tap(
      find.descendant(
        of: find.byType(FloatingTabBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    await scrollClear(
      tester,
      find.byKey(_switch),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect((await _prefs(db)).trackEffort, isTrue);
    expect(find.text('Effort scale'), findsOneWidget);

    await tapOn(tester, find.byKey(_switch));
    expect((await _prefs(db)).trackEffort, isFalse);
    expect(find.text('Effort scale'), findsNothing);

    await tapOn(tester, find.byKey(_switch));
    expect((await _prefs(db)).trackEffort, isTrue);
    expect(find.text('Effort scale'), findsOneWidget);
    await closeApp(tester);
  });
}
