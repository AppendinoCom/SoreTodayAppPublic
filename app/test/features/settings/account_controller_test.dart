import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/account/account_providers.dart';
import 'package:soretoday/data/account/apple_sign_in_api.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/sync/account_store.dart';
import 'package:soretoday/data/sync/sync_api.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/sync/erased_part.dart';
import 'package:soretoday/domain/sync/sync_rows.dart';
import 'package:soretoday/domain/sync/sync_status.dart';
import 'package:soretoday/features/settings/account/account_controller.dart';

import '../../support/fake_auth.dart';
import '../../support/test_database.dart';

/// A server whose pushes wait until the test lets them through.
class _GatedApi implements SyncApi {
  final calls = <String>[];
  Completer<void>? gate;

  @override
  Future<PushAnswer> push(List<SyncRow> rows) async {
    calls.add('push');
    await gate?.future;
    return const PushAnswer(rejected: []);
  }

  @override
  Future<PullPage> pull(int cursor, {int limit = 1000}) async {
    calls.add('pull');
    return PullPage(rows: const [], cursor: cursor, hasMore: false);
  }

  @override
  Future<void> erase(Set<ErasedPart> parts) async => calls.add('erase');

  @override
  Future<bool> deleteAccount() async {
    calls.add('delete');
    return true;
  }
}

/// A server without a Sign in with Apple key.
class _AppleApi implements AppleSignInApi {
  final codes = <String>[];

  @override
  Future<void> handOver(String code) async {
    codes.add(code);
    throw const SyncFailure(SyncProblem.server, 503);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(done(), isTrue);
  }

  test('deleting the account waits for a running sync, then sends '
      'nothing more', () async {
    await AccountStore(db).adopt('lifter', sendAll: false);
    await GymRepository(db).save(const Gym(id: 'g', name: 'Home'));
    final api = _GatedApi()..gate = Completer<void>();
    final auth = FakeAuthGateway(signedIn: FakeAuthGateway().nextUser);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        authGatewayProvider.overrideWithValue(auth),
        syncApiProvider.overrideWithValue(api),
        syncDebounceProvider.overrideWithValue(Duration.zero),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(accountControllerProvider.notifier);

    // The sync at start is under way: its push waits on the server.
    await until(() => api.calls.contains('push'));
    final deleted = controller.deleteAccount();
    // An edit now would sync again; it must not while the account goes.
    await GymRepository(db).save(const Gym(id: 'g2', name: 'Work'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(api.calls, ['push']);

    api.gate!.complete();
    expect(await deleted, AccountDeletion.done);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(api.calls, ['push', 'pull', 'delete']);
    expect(auth.current, isNull);
    expect(await AccountStore(db).owner(), isNull);
  });

  test('Sign in with Apple hands its code over, and a server that cannot take '
      'it changes nothing', () async {
    final auth = FakeAuthGateway()..appleCode = 'code-1';
    final apple = _AppleApi();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        authGatewayProvider.overrideWithValue(auth),
        syncApiProvider.overrideWithValue(_GatedApi()),
        appleSignInApiProvider.overrideWithValue(apple),
        syncDebounceProvider.overrideWithValue(Duration.zero),
      ],
    );
    addTearDown(container.dispose);
    container.read(accountControllerProvider);

    await auth.signInWithApple();
    await until(() => apple.codes.isNotEmpty);
    expect(apple.codes, ['code-1']);
    await until(
      () => container.read(accountControllerProvider).sync.lastSyncedAt != null,
    );
    expect(container.read(accountControllerProvider).user, auth.nextUser);
  });
}
