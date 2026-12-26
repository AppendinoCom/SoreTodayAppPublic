import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account/server_connection.dart';
import 'account/server_document.dart';

/// `--dart-define=SOURCE_URL=https://…`: where the code of this very build is.
/// Whoever gives the app to others gives it, as AGPL-3.0 asks.
const _buildSource = String.fromEnvironment('SOURCE_URL');

/// Where the code of this build is when no server says otherwise; `null`
/// when it was built without the address.
final appSourceProvider = Provider<Uri?>((ref) {
  final url = Uri.tryParse(_buildSource.trim());
  return url == null || url.host.isEmpty ? null : url;
});

/// `--dart-define=SOURCE_LINK=off` leaves the row out of About, for a build
/// that goes out while the repository is private and the link ends in a 404.
const _buildSwitch = String.fromEnvironment('SOURCE_LINK');

/// Whether this build shows where its source code is.
final sourceLinkShownProvider = Provider<bool>(
  (ref) => _buildSwitch.trim().toLowerCase() != 'off',
);

/// The source code of the server the app talks to (`urls.source` of its
/// instance document), which AGPL-3.0 asks to offer every user; the build's
/// own on this device only or when the server names none.
final sourceCodeProvider = FutureProvider<Uri?>((ref) async {
  final own = ref.watch(appSourceProvider);
  final server = ref.watch(serverConnectionProvider).server;
  if (server?.sourceUrl case final url?) return url;
  // Offline or an older server: the build's own repository still holds it.
  final document = await ref.watch(serverDocumentProvider.future);
  return document?.sourceUrl ?? own;
}, retry: (retryCount, error) => null);

/// The address as one short line: `github.com/example/soretoday`.
String sourceLabel(Uri url) =>
    '${url.host}${url.path}'.replaceAll(RegExp(r'/+$'), '');
