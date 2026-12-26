import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../data/account/instance_reader.dart';
import '../../../data/account/server_connection.dart';
import '../../../domain/account/data_home.dart';
import '../../../domain/account/server_instance.dart';
import 'account_controller.dart';

/// Connects to where the lifter keeps their data (ADR 0003) and starts
/// syncing the signed-in account (once now, then as the app is used).
/// The kept copy of another server is used at once and read again in the
/// background, so a server that does not answer never holds up the start.
Future<void> startAccount(ProviderContainer container) async {
  final kept = await container.read(serverStoreProvider).load();
  final choice = initialChoice(
    kept,
    buildHasServer: container.read(buildServerProvider) != null,
  );
  await container.read(serverConnectionProvider.notifier).connect(choice);
  container.read(accountControllerProvider);
  if (choice.home == DataHome.otherServer) {
    unawaited(refreshOtherServer(container, choice));
  }
}

/// Keeps the server's newest description and connects with it when it
/// changed; a server that does not answer keeps the copy there is.
@visibleForTesting
Future<void> refreshOtherServer(
  ProviderContainer container,
  DataHomeChoice choice, {
  Future<ServerInstance> Function(Uri api)? lookup,
}) async {
  final server = choice.server;
  if (server == null) return;
  final client = http.Client();
  try {
    final fresh = await (lookup ?? (api) => readServerInstance(api, client))(
      server.api,
    );
    final current = container.read(serverConnectionProvider).choice;
    if (!current.sameAs(choice)) return;
    final renewed = DataHomeChoice(
      DataHome.otherServer,
      server: fresh,
      checkedAt: DateTime.now(),
    );
    await container.read(serverStoreProvider).save(renewed);
    // A server that changed its key or sign-in address counts at once, not
    // at the next start; an unchanged one keeps the connection it has.
    if (fresh != server) {
      await container.read(serverConnectionProvider.notifier).connect(renewed);
    }
  } on Object catch (error) {
    debugPrint('Server not refreshed: ${error.runtimeType}');
  } finally {
    client.close();
  }
}
