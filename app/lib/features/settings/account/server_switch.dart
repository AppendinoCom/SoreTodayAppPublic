import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/account/account_providers.dart';
import '../../../data/account/server_connection.dart';
import '../../../domain/account/data_home.dart';
import 'account_controller.dart';

/// Moves the lifter's data home to [choice] (ADR 0003): signs out of the
/// server there was, forgets which account the data here belonged to,
/// keeps the choice and connects sign-in to the new server. The training
/// on the phone stays; the next sign-in takes it up (adopt).
Future<void> switchDataHome(WidgetRef ref, DataHomeChoice choice) async {
  final current = ref.read(serverConnectionProvider).choice;
  final store = ref.read(serverStoreProvider);
  if (current.sameAs(choice)) {
    // The same place, perhaps newer details of it: kept for the next start.
    await store.save(choice);
    return;
  }
  if (ref.read(accountControllerProvider).user != null) {
    await ref.read(accountControllerProvider.notifier).signOut();
  }
  await ref.read(accountStoreProvider).forget();
  await store.save(choice);
  await ref.read(serverConnectionProvider.notifier).connect(choice);
}
