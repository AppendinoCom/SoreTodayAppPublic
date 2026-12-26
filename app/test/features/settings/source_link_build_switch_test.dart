// scripts/verify.sh runs this file a second time with
// --dart-define=SOURCE_LINK=off, so both kinds of build are checked with
// the switch as the compiler sees it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/account/server_connection.dart';
import 'package:soretoday/features/settings/source_code.dart';

import '../../support/test_database.dart';
import '../../support/training_app.dart' show closeApp;
import 'settings_harness.dart';

const _off = String.fromEnvironment('SOURCE_LINK') == 'off';

void main() {
  testWidgets('About has the source code only in a build with the link', (
    tester,
  ) async {
    final db = testDatabase();
    addTearDown(db.close);
    final harness = SettingsHarness(
      tester,
      db,
      overrides: [
        buildServerProvider.overrideWithValue(null),
        appSourceProvider.overrideWithValue(
          Uri.parse('https://github.com/example/soretoday'),
        ),
      ],
    );
    await harness.pump();
    // The last row that is always there, so the whole group is built.
    await harness.reveal(find.text('Licences'));
    await tester.drag(find.text('Licences'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('settings_source_code')),
      _off ? findsNothing : findsOneWidget,
    );
    await closeApp(tester);
  });
}
