import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/proposal_day.dart' show healthStoreName;
import '../settings_widgets.dart';

/// The one Wellness row of Profile, in a block of its own; its second line
/// says what is on. It opens Profile → Wellness (docs/WELLNESS.md §5.3).
class WellnessProfileRow extends ConsumerWidget {
  const WellnessProfileRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final health = ref.watch(healthEnabledProvider).value ?? false;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: SettingsCard(
        children: [
          SettingsTile(
            key: const Key('settings_wellness'),
            icon: Icons.speed_rounded,
            color: c.acd,
            tint: c.acl,
            title: l10n.tabWellness,
            subtitle: !prefs.wellnessActive
                ? l10n.wlRowOff
                : health
                ? l10n.wlRowOnWith(healthStoreName(l10n))
                : l10n.wlRowOn,
            onTap: () => context.push(wellnessSettingsRoute),
          ),
        ],
      ),
    );
  }
}
