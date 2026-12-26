import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers.dart';
import '../sync/account_http.dart';
import '../sync/account_store.dart';
import '../sync/erasure_store.dart';
import '../sync/sync_api.dart';
import '../sync/sync_engine.dart';
import '../sync/sync_store.dart';
import 'apple_sign_in_api.dart';
import 'auth_gateway.dart';
import 'email_sign_in.dart';
import 'review_sign_in.dart';
import 'server_connection.dart';
import 'supabase_auth_gateway.dart';

export 'server_connection.dart' show appConfigProvider;

/// Signing in to the chosen server; `null` while the data lives on this
/// device only (or sign-in could not start).
final authGatewayProvider = Provider<AuthGateway?>((ref) {
  if (!ref.watch(serverConnectionProvider).connected) return null;
  if (!isSupabaseStarted) return null;
  return SupabaseAuthGateway(Supabase.instance.client.auth);
});

/// Signing in by an e-mailed code; `null` in a build without accounts.
final emailSignInProvider = Provider<EmailSignIn?>((ref) {
  final gateway = ref.watch(authGatewayProvider);
  if (gateway == null) return null;
  final server = ref.watch(serverConnectionProvider).server;
  if (server == null) return EmailSignIn(gateway, null);
  final client = http.Client();
  ref.onDispose(client.close);
  return EmailSignIn(gateway, ReviewSignIn(api: server.api, client: client));
});

/// Whether "Sign in with Apple" is offered on [platform]: only on Apple's
/// own systems, where it signs in natively.
bool offersAppleSignIn(TargetPlatform platform) =>
    platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

/// Whether this device offers "Sign in with Apple"; tests override it.
final appleSignInProvider = Provider(
  (ref) => offersAppleSignIn(defaultTargetPlatform),
);

/// Calls to the account's server as the signed-in lifter; `null` in a
/// build without accounts.
final accountHttpProvider = Provider<AccountHttp?>((ref) {
  final gateway = ref.watch(authGatewayProvider);
  if (gateway == null) return null;
  final client = http.Client();
  ref.onDispose(client.close);
  final server = ref.watch(serverConnectionProvider).server;
  if (server == null) return null;
  return AccountHttp(
    // Built for this one server: its token never goes to another.
    baseUrl: server.api,
    tokens: gateway.tokens,
    client: client,
  );
});

/// The account's server; `null` in a build without accounts.
final syncApiProvider = Provider<SyncApi?>((ref) {
  final http = ref.watch(accountHttpProvider);
  return http == null ? null : HttpSyncApi.over(http);
});

/// Tells the server about a Sign in with Apple; `null` in a build without
/// accounts.
final appleSignInApiProvider = Provider<AppleSignInApi?>((ref) {
  final http = ref.watch(accountHttpProvider);
  if (http == null) return null;
  return AppleSignInApi(
    http,
    appId: () async => (await PackageInfo.fromPlatform()).packageName,
  );
});

final syncStoreProvider = Provider(
  (ref) => SyncStore(ref.watch(databaseProvider)),
);

final accountStoreProvider = Provider(
  (ref) => AccountStore(ref.watch(databaseProvider)),
);

final erasureStoreProvider = Provider(
  (ref) => ErasureStore(ref.watch(databaseProvider)),
);

/// One sync of this device; `null` in a build without accounts.
final syncEngineProvider = Provider<SyncEngine?>((ref) {
  final api = ref.watch(syncApiProvider);
  if (api == null) return null;
  return SyncEngine(
    store: ref.watch(syncStoreProvider),
    account: ref.watch(accountStoreProvider),
    api: api,
    erasures: ref.watch(erasureStoreProvider),
    now: ref.watch(clockProvider),
  );
});
