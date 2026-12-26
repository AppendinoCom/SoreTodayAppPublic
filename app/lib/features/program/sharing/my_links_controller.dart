import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/sharing/shares_api.dart';
import '../../../data/sharing/sharing_providers.dart';

/// The lifter's public links; `null` while the data lives on this device
/// only. Not retried on its own, so a failure shows (pull to refresh).
final myLinksProvider = FutureProvider.autoDispose<List<PublicLink>?>((
  ref,
) async {
  final api = ref.watch(sharesApiProvider);
  if (api == null) return null;
  return api.list();
}, retry: (retryCount, error) => null);
