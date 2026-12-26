import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/account/account_providers.dart';
import 'package:soretoday/data/account/auth_gateway.dart';
import 'package:soretoday/data/account/server_connection.dart';
import 'package:soretoday/data/account/server_store.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/sync/account_store.dart';
import 'package:soretoday/data/sync/sync_api.dart';
import 'package:soretoday/domain/account/data_home.dart';
import 'package:soretoday/domain/account/server_instance.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/features/settings/account/account_controller.dart';
import 'package:soretoday/features/settings/account/account_start.dart';
import 'package:soretoday/features/settings/account/server_sheets.dart';

import '../../support/fake_auth.dart';
import '../../support/fake_sync_server.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart' show closeApp;
import 'settings_harness.dart';

/// Sign-in that comes up for any server, without Supabase.
class _Lifecycle implements AuthLifecycle {
  final started = <Uri>[];
  int stops = 0;

  @override
  Future<bool> start(ServerInstance server) async {
    started.add(server.api);
    return true;
  }

  @override
  Future<void> stop() async => stops++;
}

final _second = ServerInstance(
  api: Uri.parse('http://127.0.0.1:3001'),
  name: 'Second local server',
  authUrl: Uri.parse('http://127.0.0.1:54321'),
  publishableKey: 'sb_publishable_local',
  signInMethods: const {'email'},
);

void main() {
  late AppDatabase db;
  late FakeSyncServer server;
  late FakeAuthGateway auth;
  late _Lifecycle lifecycle;
  late List<Uri> lookedUp;

  setUp(() {
    db = testDatabase();
    server = FakeSyncServer(now: () => DateTime.utc(2030));
    auth = FakeAuthGateway(signedIn: const AccountUser(id: 'lifter'));
    lifecycle = _Lifecycle();
    lookedUp = [];
  });
  tearDown(() => db.close());

  Future<SettingsHarness> open(
    WidgetTester tester, {
    ServerInstance? buildServer,
  }) async {
    final harness = SettingsHarness(
      tester,
      db,
      overrides: [
        authGatewayProvider.overrideWithValue(auth),
        authLifecycleProvider.overrideWithValue(lifecycle),
        buildServerProvider.overrideWithValue(buildServer),
        instanceLookupProvider.overrideWithValue((api) async {
          lookedUp.add(api);
          if (api.port != 3001) {
            throw const InstanceFailure(InstanceProblem.unreachable);
          }
          return _second;
        }),
        syncApiProvider.overrideWithValue(
          HttpSyncApi(
            baseUrl: Uri.parse('https://api.test'),
            tokens: auth.tokens,
            client: server.client,
          ),
        ),
        syncDebounceProvider.overrideWithValue(Duration.zero),
      ],
    );
    await harness.pump();
    return harness;
  }

  Future<void> enterAddress(WidgetTester tester, String address) async {
    await tester.enterText(
      find.byKey(const ValueKey('server_address')),
      address,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('server_check')));
    await tester.pumpAndSettle();
  }

  testWidgets('another server: its name and address, a yes, then sign out '
      'of the old one and the new one kept', (tester) async {
    await AccountStore(db).adopt('lifter', sendAll: false);
    final harness = await open(tester);
    await harness.tapRow('account_data_home');
    expect(find.text('This device only'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('data_home_other')));
    await tester.pumpAndSettle();

    await enterAddress(tester, 'http://api.example.test');
    expect(find.byKey(const ValueKey('server_problem')), findsOneWidget);
    expect(find.textContaining('does not use https'), findsOneWidget);
    expect(lookedUp, isEmpty);

    await enterAddress(tester, '127.0.0.1:3001');
    expect(lookedUp, [Uri.parse('http://127.0.0.1:3001')]);
    expect(find.text('Connect to Second local server?'), findsOneWidget);
    expect(find.textContaining('127.0.0.1:3001 will hold'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('server_connect')));
    await tester.pumpAndSettle();

    // Signed in: leaving asks first.
    await tester.tap(find.byKey(const ValueKey('server_switch_confirm')));
    await tester.pumpAndSettle();

    expect(auth.current, isNull);
    expect(await AccountStore(db).owner(), isNull);
    expect(lifecycle.started, [Uri.parse('http://127.0.0.1:3001')]);
    final kept = await ServerStore(SettingsRepository(db)).load();
    expect(kept?.home, DataHome.otherServer);
    expect(kept?.server, _second);
    // The new server asks to sign in at once (2026-12-21: it waited for a
    // second tap in Settings).
    expect(find.byKey(const ValueKey('sign_in_email')), findsOneWidget);
    // Its document names only e-mail, so Google is not offered.
    expect(find.text('Sign in with Google'), findsNothing);
    expect(find.text('Sign in with Apple'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('sign_in_later')));
    await tester.pumpAndSettle();
    await harness.reveal(find.byKey(const ValueKey('account_data_home')));
    expect(find.text('Second local server · 127.0.0.1:3001'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('this device only: says nothing more is synced, signs out '
      'and stops sign-in', (tester) async {
    await AccountStore(db).adopt('lifter', sendAll: false);
    final harness = await open(tester, buildServer: _second);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await container
        .read(serverConnectionProvider.notifier)
        .connect(DataHomeChoice.defaultServer);
    await tester.pumpAndSettle();
    final started = lifecycle.started.length;
    await harness.tapRow('account_data_home');
    await tester.tap(find.byKey(const ValueKey('data_home_device')));
    await tester.pumpAndSettle();
    expect(find.textContaining('nothing more is synced'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('server_switch_confirm')));
    await tester.pumpAndSettle();
    expect(auth.current, isNull);
    expect(lifecycle.started, hasLength(started));
    expect(lifecycle.stops, greaterThan(0));
    final kept = await ServerStore(SettingsRepository(db)).load();
    expect(kept?.home, DataHome.device);
    await closeApp(tester);
  });

  testWidgets('a server that does not let this account sync pauses sync '
      'and says so', (tester) async {
    await AccountStore(db).adopt('lifter', sendAll: false);
    server.syncWithheld = true;
    final harness = await open(tester);
    await harness.reveal(find.byKey(const ValueKey('account_sync_now')));
    expect(
      find.text(
        'This account does not sync to this server. '
        'Your training stays on this phone.',
      ),
      findsOneWidget,
    );
    final pushes = server.pushes.length;
    // An edit does not knock again; only the lifter asking does.
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('account_sync_now'))),
    );
    await container.read(accountControllerProvider.notifier).syncNow();
    expect(server.pushes.length, pushes);
    server.syncWithheld = false;
    await harness.tapRow('account_sync_now');
    expect(find.textContaining('Last synced'), findsOneWidget);
    await closeApp(tester);
  });

  test('a server whose document changed is connected with the new one at '
      'once', () async {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        authLifecycleProvider.overrideWithValue(lifecycle),
        buildServerProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);
    final choice = DataHomeChoice(DataHome.otherServer, server: _second);
    await container.read(serverConnectionProvider.notifier).connect(choice);
    expect(lifecycle.started, hasLength(1));

    await refreshOtherServer(container, choice, lookup: (_) async => _second);
    expect(lifecycle.started, hasLength(1), reason: 'unchanged: kept');

    final rekeyed = ServerInstance(
      api: _second.api,
      name: _second.name,
      authUrl: _second.authUrl,
      publishableKey: 'sb_publishable_new',
      signInMethods: const {'email'},
    );
    await refreshOtherServer(container, choice, lookup: (_) async => rekeyed);
    expect(lifecycle.started, hasLength(2));
    expect(container.read(serverConnectionProvider).server, rekeyed);
    expect((await ServerStore(SettingsRepository(db)).load())?.server, rekeyed);
  });
}
