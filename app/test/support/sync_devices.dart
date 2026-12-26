import 'package:drift/drift.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/sync/account_store.dart';
import 'package:soretoday/data/sync/erasure_store.dart';
import 'package:soretoday/data/sync/sync_api.dart';
import 'package:soretoday/data/sync/sync_engine.dart';
import 'package:soretoday/data/sync/sync_store.dart';

import 'fake_sync_server.dart';
import 'test_database.dart';

/// The tokens of a signed-in session in a test: [token] is sent, and a
/// refused one is renewed to [renewed] (`null`: the session is over).
class FakeTokens implements SessionTokens {
  String? token = 'token-1';
  String? renewed;
  int refreshes = 0;

  @override
  Future<String?> accessToken() async => token;

  @override
  Future<String?> refresh() async {
    refreshes++;
    token = renewed;
    return renewed;
  }
}

/// One device of a lifter: its own database, syncing with [server].
class TestDevice {
  TestDevice(this.server, {int maxRows = 1000}) : db = testDatabase() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    store = SyncStore(db);
    account = AccountStore(db);
    api = HttpSyncApi(
      baseUrl: Uri.parse('https://api.test'),
      tokens: tokens,
      client: server.client,
    );
    engine = SyncEngine(
      store: store,
      account: account,
      api: api,
      erasures: ErasureStore(db),
      now: server.now,
      maxRows: maxRows,
    );
  }

  final FakeSyncServer server;
  final AppDatabase db;
  final tokens = FakeTokens();
  late final SyncStore store;
  late final AccountStore account;
  late final HttpSyncApi api;
  late final SyncEngine engine;

  /// Signs in as the lifter for the first time on this device, with
  /// *Sync health data* answered by [health] (`null`: not yet).
  Future<void> signIn({String user = 'lifter', bool? health = true}) async {
    await account.adopt(user, sendAll: await account.hasData());
    if (health != null) await account.setSendsHealth(sends: health);
  }

  Future<bool> sync() async => (await engine.run()).changed;

  /// Pretends the waiting change of a row was made at [at].
  Future<void> changedAt(String collection, String id, String at) =>
      db.customUpdate(
        'UPDATE sync_outbox SET changed_at = ? WHERE collection = ? '
        'AND row_id = ?',
        variables: [
          Variable<String>(at),
          Variable<String>(collection),
          Variable<String>(id),
        ],
      );

  /// Pretends every waiting change was made at [at].
  Future<void> allChangedAt(String at) => db.customUpdate(
    'UPDATE sync_outbox SET changed_at = ?',
    variables: [Variable<String>(at)],
  );

  Future<void> close() => db.close();
}
