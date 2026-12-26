import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/account/account_providers.dart';
import '../../../data/account/capabilities_api.dart';
import '../../../domain/account/account_capabilities.dart';
import 'account_controller.dart';

/// What the signed-in account may do on its server (ADR 0002), read once
/// after sign-in and held while the app runs; `null` while nobody is
/// signed in or the server did not say. Read again for another account.
final accountCapabilitiesProvider = FutureProvider<AccountCapabilities?>((
  ref,
) async {
  final user = ref.watch(accountControllerProvider.select((s) => s.user?.id));
  final http = ref.watch(accountHttpProvider);
  if (user == null || http == null) return null;
  try {
    return await fetchCapabilities(http);
  } on Object catch (error) {
    // Not knowing marks nothing off: the server refuses what it withholds.
    debugPrint('Capabilities not read: ${error.runtimeType}');
    return null;
  }
});
