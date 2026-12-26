import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/coaching/plan_manager.dart';
import '../providers.dart';
import '../sync/account_http.dart';
import 'account_providers.dart';
import 'coach_api.dart';

/// The lifter's coaching profile on the server; `null` in a build without
/// accounts.
final coachApiProvider = Provider<CoachApi?>((ref) {
  final http = ref.watch(accountHttpProvider);
  return http == null ? null : HttpCoachApi(http);
});

/// The device setting that remembers the coach between starts and while
/// offline (never synced: it is the server's answer for this device).
const planManagerKey = 'coach.planManager';

/// The coach who manages the lifter's plan, as last heard from the server;
/// `null` when none does. While one does, the app offers no editing of
/// programs, routines, folders and planned sessions.
final planManagerProvider =
    AsyncNotifierProvider<PlanManagerController, PlanManager?>(
      PlanManagerController.new,
    );

class PlanManagerController extends AsyncNotifier<PlanManager?> {
  @override
  Future<PlanManager?> build() async {
    final stored = await ref.read(settingsRepositoryProvider).all();
    return PlanManager.fromJson(stored[planManagerKey]);
  }

  /// Asks the server again; an unreachable server keeps what was known.
  Future<void> refresh() async {
    final api = ref.read(coachApiProvider);
    if (api == null) return;
    final CoachProfile profile;
    try {
      profile = await api.profile();
    } on SyncFailure {
      return;
    }
    await ref.read(coachClientsProvider.notifier).keep(profile.clients);
    await _keep(profile.coach);
  }

  /// Forgets the coach: nobody is signed in any more.
  Future<void> forget() => _keep(null);

  /// Stores only a change: every write to the settings schedules a sync,
  /// and a refresh follows every sync.
  Future<void> _keep(PlanManager? manager) async {
    final known = await future;
    if (known == manager) return;
    await ref
        .read(settingsRepositoryProvider)
        .put(planManagerKey, manager?.toJson());
    state = AsyncData(manager);
  }
}

/// The synced setting behind "I'm a coach" (docs/adr/0005-coach-features.md).
const coachModeKey = 'coaching.coachMode';

/// How many clients the lifter coaches, as the server last said; kept on
/// the device by [PlanManagerController.refresh] after every sync.
const coachClientsKey = 'coach.clients';

final coachClientsProvider = NotifierProvider<CoachClients, int>(
  CoachClients.new,
);

class CoachClients extends Notifier<int> {
  @override
  int build() {
    ref
        .read(settingsRepositoryProvider)
        .all()
        .then((all) => state = (all[coachClientsKey] as num?)?.toInt() ?? 0);
    return 0;
  }

  Future<void> keep(int clients) async {
    if (clients == state) return;
    state = clients;
    await ref.read(settingsRepositoryProvider).put(coachClientsKey, clients);
  }
}
