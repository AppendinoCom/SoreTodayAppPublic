import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/account/server_connection.dart';
import '../../../domain/account/server_instance.dart';
import 'server_sheets.dart';

/// What the server the app talks to says about itself now, its links
/// included (`GET /v1/instance`): the chosen server, or the build's own on
/// this device only. `null` when there is none or it does not answer.
final serverDocumentProvider = FutureProvider<ServerInstance?>((ref) async {
  final server = ref.watch(serverConnectionProvider).server;
  final api = server?.api ?? ref.watch(buildServerProvider)?.api;
  if (api == null) return null;
  try {
    return await ref.watch(instanceLookupProvider)(api);
  } on Object {
    // Offline, or nobody there: whoever needs it asks again.
    return null;
  }
}, retry: (retryCount, error) => null);
