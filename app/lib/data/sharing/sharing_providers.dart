import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../domain/export/share_link.dart';
import '../../domain/export/shared_plan.dart';
import '../account/account_providers.dart';
import 'shared_plan_reader.dart';
import 'shares_api.dart';

/// The lifter's public links on their server; `null` while the data lives
/// on this device only.
final sharesApiProvider = Provider<SharesApi?>((ref) {
  final http = ref.watch(accountHttpProvider);
  return http == null ? null : HttpSharesApi(http);
});

/// Reads the plan behind a link, of any server and without an account.
final sharedPlanReaderProvider =
    Provider<Future<SharedPlan> Function(ShareLink link)>((ref) {
      final client = http.Client();
      ref.onDispose(client.close);
      return (link) => readSharedPlan(link, client);
    });
