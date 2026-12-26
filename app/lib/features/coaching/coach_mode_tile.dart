import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';

import '../../data/account/plan_manager_providers.dart';
import '../../data/providers.dart';
import '../../data/coaching/coach_more_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/settings_widgets.dart';

/// "I'm a coach" as set on this device, synced with the account.
final coachModeSettingProvider = AsyncNotifierProvider<CoachModeSetting, bool>(
  CoachModeSetting.new,
);

class CoachModeSetting extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    // Read again when a sync or a reset changes the data: the switch may
    // have come from the web or another phone.
    ref.watch(dataEpochProvider);
    return (await ref.read(settingsRepositoryProvider).all())[coachModeKey] ==
        true;
  }

  Future<void> set(bool on) async {
    state = AsyncData(on);
    await ref.read(settingsRepositoryProvider).put(coachModeKey, on);
  }
}

/// "I'm a coach": shows the coach side of Coaching on the web (clients,
/// invite links, the overview). A lifter with clients is a coach whatever
/// the switch says, so it stays on until the last client leaves.
class CoachModeTile extends ConsumerWidget {
  const CoachModeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clients = ref.watch(coachClientsProvider);
    if (clients > 0) {
      return SettingsTile(
        key: const ValueKey('coach_mode_locked'),
        icon: Icons.school_outlined,
        title: l10n.coachModeTitle,
        subtitle: l10n.coachModeOnWithClients(clients),
      );
    }
    return SwitchTile(
      key: const ValueKey('coach_mode'),
      icon: Icons.school_outlined,
      title: l10n.coachModeTitle,
      subtitle: l10n.coachModeHint,
      value: ref.watch(coachModeSettingProvider).value ?? false,
      onChanged: (on) => ref.read(coachModeSettingProvider.notifier).set(on),
    );
  }
}

/// The coach's clients, while "I'm a coach" is on (or clients make it on).
class CoachClientsTile extends ConsumerWidget {
  const CoachClientsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clients = ref.watch(coachClientsProvider);
    final on = ref.watch(coachModeSettingProvider).value ?? false;
    if (!on && clients == 0) return const SizedBox.shrink();
    final unread = ref.watch(coachUnreadProvider).value ?? 0;
    return SettingsTile(
      key: const ValueKey('coach_clients'),
      icon: Icons.groups_outlined,
      title: l10n.coachClientsRow,
      subtitle: [
        l10n.coachClientsCount(clients),
        if (unread > 0) l10n.coachUnread(unread),
      ].join(' · '),
      onTap: () => context.push(coachClientsRoute),
    );
  }
}
