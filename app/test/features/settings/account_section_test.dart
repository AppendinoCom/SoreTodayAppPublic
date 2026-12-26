import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soretoday/data/account/account_providers.dart';
import 'package:soretoday/data/account/auth_gateway.dart';
import 'package:soretoday/data/account/email_sign_in.dart';
import 'package:soretoday/data/account/review_sign_in.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/sync/account_store.dart';
import 'package:soretoday/data/sync/sync_api.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/features/settings/account/account_controller.dart';
import 'package:soretoday/features/settings/settings_widgets.dart';
import 'package:soretoday/features/settings/wellness/wellness_settings_page.dart';

import '../../support/fake_auth.dart';
import '../../support/fake_sync_server.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart' show closeApp;
import 'settings_harness.dart';

void main() {
  late AppDatabase db;
  late FakeSyncServer server;
  late FakeAuthGateway auth;

  setUp(() {
    db = testDatabase();
    server = FakeSyncServer(now: () => DateTime.utc(2030));
    auth = FakeAuthGateway();
  });
  tearDown(() => db.close());

  Future<SettingsHarness> open(
    WidgetTester tester, {
    bool apple = true,
    List<Override> overrides = const [],
  }) async {
    final harness = SettingsHarness(
      tester,
      db,
      overrides: [
        authGatewayProvider.overrideWithValue(auth),
        appleSignInProvider.overrideWithValue(apple),
        syncApiProvider.overrideWithValue(
          HttpSyncApi(
            baseUrl: Uri.parse('https://api.test'),
            tokens: auth.tokens,
            client: server.client,
          ),
        ),
        syncDebounceProvider.overrideWithValue(Duration.zero),
        ...overrides,
      ],
    );
    await harness.pump();
    await harness.reveal(find.text('Account'));
    return harness;
  }

  /// A test of the account section, with the app taken down after it so
  /// that no database watcher outlives it.
  void accountTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        await body(tester);
        await closeApp(tester);
      });

  accountTest('signed out, it offers the three ways in', (tester) async {
    await open(tester);
    expect(find.text('Sign in with Apple'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('Sign in with e-mail'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
  });

  accountTest('off Apple devices there is no Apple sign-in', (tester) async {
    await open(tester, apple: false);
    expect(find.text('Sign in with Apple'), findsNothing);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('Sign in with e-mail'), findsOneWidget);
  });

  test('Apple sign-in is offered on iOS and macOS only', () {
    expect(
      [
        for (final platform in TargetPlatform.values)
          if (offersAppleSignIn(platform)) platform,
      ],
      [TargetPlatform.iOS, TargetPlatform.macOS],
    );
  });

  accountTest('an e-mail code signs in, and the data here goes up', (
    tester,
  ) async {
    await GymRepository(db).save(const Gym(id: 'g', name: 'Home'));
    final harness = await open(tester);
    await harness.tap(find.text('Sign in with e-mail'));
    await tester.enterText(
      find.byKey(const ValueKey('account_email')),
      'me@example.com',
    );
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(auth.sentCodes, ['me@example.com']);

    await tester.enterText(find.byKey(const ValueKey('account_code')), '000');
    await tester.pump();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('That code did not work'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('account_code')),
      '123456',
    );
    await tester.pump();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await harness.reveal(find.text('me@example.com'));
    expect(find.textContaining('Last synced'), findsOneWidget);
    expect(server.live(SyncCollection.gyms, 'g')?['name'], 'Home');
    expect(await AccountStore(db).owner(), 'lifter');
  });

  accountTest('the reviewers’ demo account signs in with the code they were '
      'given, and is mailed nothing', (tester) async {
    final asked = <http.Request>[];
    final review = ReviewSignIn(
      api: Uri.parse('https://api.test'),
      client: MockClient((request) async {
        asked.add(request);
        return http.Response('{"code":"${auth.code}"}', 200);
      }),
    );
    final harness = await open(
      tester,
      overrides: [
        emailSignInProvider.overrideWithValue(EmailSignIn(auth, review)),
      ],
    );
    await harness.tap(find.text('Sign in with e-mail'));
    await tester.enterText(
      find.byKey(const ValueKey('account_email')),
      'review@soretoday.app',
    );
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(auth.sentCodes, isEmpty);
    expect(asked, isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('account_code')),
      '80412975',
    );
    await tester.pump();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(asked, hasLength(1));
    expect(auth.current?.email, 'review@soretoday.app');
    expect(find.byKey(const ValueKey('account_code')), findsNothing);
  });

  accountTest('a failed sync says why and the next one goes through', (
    tester,
  ) async {
    auth = FakeAuthGateway(signedIn: auth.nextUser);
    await AccountStore(db).adopt('lifter', sendAll: false);
    server.offline = true;
    final harness = await open(tester);
    await harness.reveal(find.byKey(const ValueKey('account_sync_now')));
    expect(find.textContaining('No connection'), findsOneWidget);

    server.offline = false;
    await harness.tapRow('account_sync_now');
    expect(find.textContaining('Last synced'), findsOneWidget);
  });

  accountTest('signing out keeps the data here', (tester) async {
    auth = FakeAuthGateway(signedIn: auth.nextUser);
    await AccountStore(db).adopt('lifter', sendAll: false);
    await GymRepository(db).save(const Gym(id: 'g', name: 'Home'));
    final harness = await open(tester);
    await harness.tap(find.text('Sign out'));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    await harness.reveal(find.text('Sign in with Apple'));
    expect(await GymRepository(db).all(), hasLength(1));
    expect(await AccountStore(db).owner(), 'lifter');
  });

  accountTest('another account asks before it replaces the data here', (
    tester,
  ) async {
    await AccountStore(db).adopt('someone-else', sendAll: false);
    await GymRepository(db).save(const Gym(id: 'g', name: 'Theirs'));
    final harness = await open(tester);
    await harness.tap(find.text('Sign in with Apple'));
    expect(find.text("This phone holds another account's data"), findsWidgets);
    expect(find.text('Back up first'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('account_switch_replace')));
    await tester.pumpAndSettle();
    expect(await GymRepository(db).all(), isEmpty);
    expect(await AccountStore(db).owner(), 'lifter');
    // The other account's gym was never sent to this one.
    expect(server.has(SyncCollection.gyms, 'g'), isFalse);
  });

  accountTest('another account signs out again when the lifter says so', (
    tester,
  ) async {
    await AccountStore(db).adopt('someone-else', sendAll: false);
    await GymRepository(db).save(const Gym(id: 'g', name: 'Theirs'));
    final harness = await open(tester);
    await harness.tap(find.text('Sign in with Apple'));
    await tester.tap(find.text('Sign out again'));
    await tester.pumpAndSettle();
    expect(auth.current, isNull);
    expect(await GymRepository(db).all(), hasLength(1));
    expect(await AccountStore(db).owner(), 'someone-else');
  });

  accountTest('deleting the account asks for the word, then signs out', (
    tester,
  ) async {
    auth = FakeAuthGateway(
      signedIn: const AccountUser(id: 'lifter', email: 'a@b.c'),
    );
    await AccountStore(db).adopt('lifter', sendAll: false);
    final harness = await open(tester);
    await harness.tap(find.text('Delete account'));
    await tester.enterText(
      find.byKey(const ValueKey('confirm_word')),
      'DELETE',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete for good'));
    await tester.pumpAndSettle();
    expect(server.accountDeletions, 1);
    expect(auth.current, isNull);
    expect(await AccountStore(db).owner(), isNull);
  });

  accountTest('it says so when the server could not delete the sign-in', (
    tester,
  ) async {
    auth = FakeAuthGateway(
      signedIn: const AccountUser(id: 'lifter', email: 'a@b.c'),
    );
    await AccountStore(db).adopt('lifter', sendAll: false);
    server.authUser = 'not_configured';
    final harness = await open(tester);
    await harness.tap(find.text('Delete account'));
    await tester.enterText(
      find.byKey(const ValueKey('confirm_word')),
      'DELETE',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete for good'));
    await tester.pumpAndSettle();
    expect(auth.current, isNull);
    expect(
      find.text('Your data is deleted, your sign-in is not'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('sign_in_stays_done')));
    await tester.pumpAndSettle();
    expect(
      find.text('Your data is deleted, your sign-in is not'),
      findsNothing,
    );
  });

  accountTest('it names all that syncs, health data apart', (tester) async {
    final harness = await open(tester);
    Finder inRow(String key, String pattern) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.textContaining(RegExp(pattern, dotAll: true)),
    );
    const own = 'heart rate of cardio.*birth year, body weight';
    const health =
        'Sleep, heart rate, HRV.*steps, active energy, VO2 max, scores '
        'and check-ins';
    await harness.reveal(find.byKey(const ValueKey('account_what_syncs')));
    expect(
      inRow('account_what_syncs', '$own.*Only if you turn it on.*$health'),
      findsOneWidget,
    );

    await harness.tap(find.text('Sign in with Apple'));
    await tester.tap(find.byKey(const ValueKey('health_sync_no')));
    await tester.pumpAndSettle();
    await harness.reveal(find.byKey(const ValueKey('account_health_sync')));
    expect(inRow('account_what_syncs', own), findsOneWidget);
    expect(inRow('account_health_sync', health), findsOneWidget);
  });

  group('health data', () {
    Future<void> storeDay() =>
        WellnessRepository(db)
            .put(WellnessDay(day: CalendarDay(2026, 12, 13), steps: 4000), _t0);
    bool isInAccount() =>
        server.live(SyncCollection.wellnessDays, '2026-12-13') != null;
    bool isOn(WidgetTester tester) => tester
        .widget<SwitchTile>(find.byKey(const ValueKey('account_health_sync')))
        .value;

    accountTest('signing in asks once, and sends it on a yes only', (
      tester,
    ) async {
      await storeDay();
      final harness = await open(tester);
      await harness.tap(find.text('Sign in with Apple'));
      expect(find.text('Sync health data too?'), findsOneWidget);
      expect(server.pushes, isNotEmpty);
      expect(isInAccount(), isFalse);

      await tester.tap(find.byKey(const ValueKey('health_sync_yes')));
      await tester.pumpAndSettle();
      expect(isInAccount(), isTrue);
      await harness.reveal(find.byKey(const ValueKey('account_health_sync')));
      expect(isOn(tester), isTrue);

      // The same account is not asked again.
      await harness.tap(find.text('Sign out'));
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();
      await harness.tap(find.text('Sign in with Apple'));
      expect(find.text('Sync health data too?'), findsNothing);
      expect(isOn(tester), isTrue);
    });

    accountTest('closing the question means no; the switch turns it on '
        'later', (tester) async {
      await storeDay();
      final harness = await open(tester);
      await harness.tap(find.text('Sign in with Apple'));
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text('Sync health data too?'), findsNothing);
      expect(await AccountStore(db).sendsHealth(), isFalse);
      expect(isInAccount(), isFalse);

      await harness.tapRow('account_health_sync');
      expect(isOn(tester), isTrue);
      expect(isInAccount(), isTrue);
    });

    accountTest('the e-mail sign-in asks too, once its sheet is gone', (
      tester,
    ) async {
      final harness = await open(tester);
      await harness.tap(find.text('Sign in with e-mail'));
      await tester.enterText(
        find.byKey(const ValueKey('account_email')),
        'me@example.com',
      );
      await tester.pump();
      await tester.tap(find.text('Send code'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('account_code')),
        '123456',
      );
      await tester.pump();
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('account_code')), findsNothing);
      expect(find.text('Sync health data too?'), findsOneWidget);
    });

    accountTest('turning it off stops it and says how to delete what is '
        'there', (tester) async {
      auth = FakeAuthGateway(signedIn: auth.nextUser);
      await AccountStore(db).adopt('lifter', sendAll: false);
      await AccountStore(db).setSendsHealth(sends: true);
      final harness = await open(tester);
      await harness.tapRow('account_health_sync');
      expect(find.text('Health data no longer syncs'), findsOneWidget);
      expect(find.textContaining('Delete wellness data'), findsOneWidget);
      await storeDay();
      await tester.pumpAndSettle();
      expect(isInAccount(), isFalse);

      await tester.tap(find.byKey(const ValueKey('health_sync_off_settings')));
      await tester.pumpAndSettle();
      expect(find.byType(WellnessSettingsPage), findsOneWidget);
    });
  });
}

final _t0 = DateTime.utc(2026, 12, 13, 8);
