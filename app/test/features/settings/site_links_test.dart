import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/account/account_providers.dart';
import 'package:soretoday/data/account/server_connection.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/account/data_home.dart';
import 'package:soretoday/domain/account/server_instance.dart';
import 'package:soretoday/features/common/exercise_video.dart';

import '../../support/fake_auth.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart' show closeApp;
import 'settings_harness.dart';

class _OtherServer extends ServerConnectionController {
  @override
  ServerConnection build() {
    final server = ServerInstance(
      api: Uri.parse('https://api.example.test'),
      name: "Jana's server",
      authUrl: Uri.parse('https://auth.example.test'),
      publishableKey: 'sb_publishable_x',
      signInMethods: const {'email'},
      sourceUrl: null,
    );
    return ServerConnection(
      DataHomeChoice(DataHome.otherServer, server: server),
      server: server,
      connected: true,
    );
  }
}

void main() {
  late AppDatabase db;
  late List<Uri> opened;

  setUp(() {
    db = testDatabase();
    opened = [];
  });
  tearDown(() => db.close());

  Future<SettingsHarness> open(
    WidgetTester tester, {
    bool otherServer = false,
  }) async {
    final harness = SettingsHarness(
      tester,
      db,
      overrides: [
        authGatewayProvider.overrideWithValue(FakeAuthGateway()),
        appleSignInProvider.overrideWithValue(true),
        syncApiProvider.overrideWithValue(null),
        if (otherServer)
          serverConnectionProvider.overrideWith(_OtherServer.new),
        openLinkProvider.overrideWithValue((link) async {
          opened.add(link);
          return true;
        }),
      ],
    );
    await harness.pump();
    return harness;
  }

  testWidgets('About opens the privacy policy, the terms and support', (
    tester,
  ) async {
    final harness = await open(tester);
    await harness.tapRow('settings_privacy');
    await harness.tapRow('settings_terms');
    await harness.tapRow('settings_support');
    expect(opened.map((link) => '$link'), [
      'https://soretoday.app/privacy',
      'https://soretoday.app/terms',
      'https://soretoday.app/support',
    ]);
    await closeApp(tester);
  });

  testWidgets('About says the app is not a medical device', (tester) async {
    final harness = await open(tester);
    await harness.reveal(find.byKey(const ValueKey('settings_health_notice')));
    expect(find.text('Not a medical device'), findsOneWidget);
    expect(find.textContaining('Ask a doctor'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('what signing in agrees to stands above the ways in', (
    tester,
  ) async {
    final harness = await open(tester);
    await harness.reveal(find.byKey(const ValueKey('sign_in_terms')));
    final note = find.textContaining('you agree to the Terms of use');
    expect(note, findsOneWidget);
    expect(
      tester.getTopLeft(note).dy,
      lessThan(tester.getTopLeft(find.text('Sign in with Apple')).dy),
    );
    await tester.tap(find.byKey(const ValueKey('sign_in_terms')));
    await tester.tap(find.byKey(const ValueKey('sign_in_privacy')));
    expect(opened.map((link) => link.path), ['/terms', '/privacy']);
    await closeApp(tester);
  });

  testWidgets("another server's owner is named for the data there", (
    tester,
  ) async {
    final harness = await open(tester, otherServer: true);
    await harness.reveal(find.byKey(const ValueKey('sign_in_terms')));
    expect(
      find.textContaining("Jana's server is run by somebody else"),
      findsOneWidget,
    );
    await closeApp(tester);
  });
}
