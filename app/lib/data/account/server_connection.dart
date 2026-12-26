import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/account/data_home.dart';
import '../../domain/account/server_instance.dart';
import '../providers.dart';
import 'app_config.dart';
import 'server_store.dart';
import 'supabase_auth_gateway.dart';

/// This build's account settings (`--dart-define`).
final appConfigProvider = Provider((ref) => AppConfig.fromEnvironment());

/// The server this build was made for ("the Sore Today server"); `null`
/// in a build without one, which offers this device and other servers.
final buildServerProvider = Provider<ServerInstance?>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.hasAccounts) return null;
  return ServerInstance(
    api: Uri.parse(config.apiBaseUrl),
    name: 'Sore Today',
    authUrl: Uri.parse(config.supabaseUrl),
    publishableKey: config.supabaseAnonKey,
    signInMethods: knownSignInMethods,
  );
});

/// Brings sign-in up for a server and down again; tests use their own.
class AuthLifecycle {
  const AuthLifecycle();

  Future<bool> start(ServerInstance server) =>
      startSupabase(url: server.authUrl.toString(), key: server.publishableKey);

  Future<void> stop() => stopSupabase();
}

final authLifecycleProvider = Provider((ref) => const AuthLifecycle());

final serverStoreProvider = Provider(
  (ref) => ServerStore(ref.watch(settingsRepositoryProvider)),
);

/// Where the lifter's data lives now and the server signed in to, if any.
class ServerConnection {
  const ServerConnection(this.choice, {this.server, this.connected = false});

  final DataHomeChoice choice;

  /// The chosen server; `null` for this device only.
  final ServerInstance? server;

  /// Sign-in to [server] is up.
  final bool connected;
}

final serverConnectionProvider =
    NotifierProvider<ServerConnectionController, ServerConnection>(
      ServerConnectionController.new,
    );

/// Connects sign-in to one server at a time. Every account provider
/// follows it, so a change makes them all start over for the new server.
class ServerConnectionController extends Notifier<ServerConnection> {
  @override
  ServerConnection build() => const ServerConnection(DataHomeChoice.device);

  /// Takes sign-in down and brings it up for [choice]'s server. Nothing
  /// keeps the old server's client while it closes.
  Future<void> connect(DataHomeChoice choice) async {
    final server = serverOf(choice, ref.read(buildServerProvider));
    final auth = ref.read(authLifecycleProvider);
    state = ServerConnection(choice, server: server);
    await auth.stop();
    if (server == null) return;
    final up = await auth.start(server);
    state = ServerConnection(choice, server: server, connected: up);
  }
}
