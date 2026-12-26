import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/account/account_providers.dart';
import 'package:soretoday/data/account/server_connection.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/sync/account_store.dart';
import 'package:soretoday/domain/account/data_home.dart';
import 'package:soretoday/domain/account/server_instance.dart';
import 'package:soretoday/features/common/exercise_video.dart';
import 'package:soretoday/features/settings/account/server_sheets.dart';

import '../../support/fake_auth.dart';
import '../../support/reveal.dart' show throwNoticeAway;
import '../../support/test_database.dart';
import '../../support/training_app.dart' show closeApp;
import 'settings_harness.dart';

ServerInstance _server({String? web}) => ServerInstance(
  api: Uri.parse('https://api.example.test'),
  name: 'Example',
  authUrl: Uri.parse('https://auth.example.test'),
  publishableKey: 'sb_publishable_x',
  signInMethods: const {'email'},
  webUrl: web == null ? null : Uri.parse(web),
);

/// Signed in to a server the lifter chose, as the phone keeps it.
class _Chosen extends ServerConnectionController {
  _Chosen(this._kept);

  final ServerInstance _kept;

  @override
  ServerConnection build() => ServerConnection(
    DataHomeChoice(DataHome.otherServer, server: _kept),
    server: _kept,
    connected: true,
  );
}

/// *MCP and API* in the account: one row to the server's web, where keys
/// and assistants are; the app has no page of its own for them.
void main() {
  late AppDatabase db;
  late List<Uri> opened;
  final row = find.byKey(const ValueKey('account_web_tools'));

  setUp(() async {
    db = testDatabase();
    opened = [];
    // This account's phone already, so signing in asks nothing.
    await AccountStore(db).adopt('lifter', sendAll: false);
  });
  tearDown(() => db.close());

  Future<SettingsHarness> open(
    WidgetTester tester, {
    ServerInstance? chosen,
    required InstanceLookup lookup,
    Future<bool> Function(Uri link)? openLink,
    bool isSignedIn = true,
  }) async {
    final harness = SettingsHarness(
      tester,
      db,
      overrides: [
        authGatewayProvider.overrideWithValue(
          FakeAuthGateway(
            signedIn: isSignedIn ? FakeAuthGateway().nextUser : null,
          ),
        ),
        // Nothing of the account asks a server here.
        accountHttpProvider.overrideWithValue(null),
        buildServerProvider.overrideWithValue(_server()),
        if (chosen != null)
          serverConnectionProvider.overrideWith(() => _Chosen(chosen)),
        instanceLookupProvider.overrideWithValue(lookup),
        openLinkProvider.overrideWithValue(
          openLink ??
              (link) async {
                opened.add(link);
                return true;
              },
        ),
      ],
    );
    await harness.pump();
    return harness;
  }

  void rowTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        await body(tester);
        await closeApp(tester);
      });

  rowTest("opens the web the build's server names", (tester) async {
    final harness = await open(
      tester,
      lookup: (_) async => _server(web: 'https://web.example.test'),
    );
    await harness.tap(row);
    expect(find.text('MCP and API'), findsOneWidget);
    expect(opened, [Uri.parse('https://web.example.test/connect')]);
  });

  rowTest('opens the web of a chosen server as the phone keeps it, under '
      'its path', (tester) async {
    final harness = await open(
      tester,
      chosen: _server(web: 'https://gym.example.test/soretoday/'),
      lookup: (_) async =>
          throw const InstanceFailure(InstanceProblem.unreachable),
    );
    await harness.tap(row);
    expect(opened, [Uri.parse('https://gym.example.test/soretoday/connect')]);
  });

  rowTest('offline it says so, and a tap once online opens it', (tester) async {
    var isOnline = false;
    final harness = await open(
      tester,
      lookup: (_) async => isOnline
          ? _server(web: 'https://web.example.test')
          : throw const InstanceFailure(InstanceProblem.unreachable),
    );
    const failed = 'The web page did not open. Try again when you are online.';
    await harness.tap(row);
    expect(find.text(failed), findsOneWidget);
    expect(opened, isEmpty);

    isOnline = true;
    await throwNoticeAway(tester);
    await harness.tap(row);
    expect(opened, [Uri.parse('https://web.example.test/connect')]);
  });

  rowTest('a phone without a browser gets the same words', (tester) async {
    final harness = await open(
      tester,
      lookup: (_) async => _server(web: 'https://web.example.test'),
      openLink: (_) async => throw PlatformException(code: 'no browser'),
    );
    await harness.tap(row);
    expect(find.textContaining('did not open'), findsOneWidget);
  });

  rowTest('signed out there is no row', (tester) async {
    final harness = await open(
      tester,
      lookup: (_) async => _server(),
      isSignedIn: false,
    );
    await harness.reveal(find.text('Account'));
    expect(row, findsNothing);
  });
}
