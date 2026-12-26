import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/gym_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'settings_widgets.dart';

/// The gym the lifter trains at and the way to all of their gyms.
class GymSection extends ConsumerWidget {
  const GymSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final gym = ref.watch(usualGymProvider);
    return SettingsGroup(
      label: l10n.gymSettingsGroup,
      children: [
        SettingsTile(
          key: const Key('settings_gyms'),
          icon: Icons.location_on_outlined,
          color: c.acd,
          tint: c.acl,
          title: gym?.name ?? l10n.gymSettingsTitle,
          subtitle: gym == null
              ? l10n.gymSettingsNone
              : l10n.gymEquipmentCount(gym.items.length),
          onTap: () => context.push(gymsRoute),
        ),
      ],
    );
  }
}
