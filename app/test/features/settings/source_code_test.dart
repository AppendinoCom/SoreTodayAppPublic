import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/account/server_connection.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/account/server_instance.dart';
import 'package:soretoday/features/settings/account/server_sheets.dart';
import 'package:soretoday/features/settings/source_code.dart';

import '../../support/test_database.dart';
import '../../support/training_app.dart' show closeApp;
import 'settings_harness.dart';

final _own = Uri.parse('https://github.com/example/soretoday');

ServerInstance _server({Uri? source}) => ServerInstance(
  api: Uri.parse('https://api.example.test'),
  name: 'Example',
  authUrl: Uri.parse('https://auth.example.test'),
  publishableKey: 'sb_publishable_x',
  signInMethods: const {'email'},
  sourceUrl: source,
);

void main() {
  Future<Uri?> sourceWith(List<Override> overrides) async {
    final container = ProviderContainer(
      overrides: [appSourceProvider.overrideWithValue(_own), ...overrides],
    );
    addTearDown(container.dispose);
    return container.read(sourceCodeProvider.future);
  }

  test("the build server's document names the source", () async {
    final source = Uri.parse('https://git.example.test/soretoday');
    expect(
      await sourceWith([
        buildServerProvider.overrideWithValue(_server()),
        instanceLookupProvider.overrideWithValue(
          (_) async => _server(source: source),
        ),
      ]),
      source,
    );
  });

  test("on this device only, or a server that does not answer, it is the build's own", () async {
    expect(
      await sourceWith([buildServerProvider.overrideWithValue(null)]),
      _own,
    );
    expect(
      await sourceWith([
        buildServerProvider.overrideWithValue(_server()),
        instanceLookupProvider.overrideWithValue(
          (_) async => throw const InstanceFailure(InstanceProblem.unreachable),
        ),
      ]),
      _own,
    );
  });

  Future<void> openAbout(WidgetTester tester, Uri? source) async {
    final AppDatabase db = testDatabase();
    addTearDown(db.close);
    final harness = SettingsHarness(
      tester,
      db,
      overrides: [
        buildServerProvider.overrideWithValue(null),
        appSourceProvider.overrideWithValue(source),
      ],
    );
    await harness.pump();
    // The last row that is always there, so the whole group is built.
    await harness.reveal(find.text('Licences'));
    await tester.drag(find.text('Licences'), const Offset(0, -400));
    await tester.pumpAndSettle();
  }

  testWidgets('every lifter finds the source code in About', (tester) async {
    await openAbout(tester, _own);
    expect(find.text('Source code'), findsOneWidget);
    expect(
      find.text('AGPL-3.0 · github.com/example/soretoday'),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('a build without an address offers none', (tester) async {
    await openAbout(tester, null);
    expect(find.byKey(const ValueKey('settings_source_code')), findsNothing);
    await closeApp(tester);
  });
}
