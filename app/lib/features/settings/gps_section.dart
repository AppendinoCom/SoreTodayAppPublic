import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/gps_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'settings_widgets.dart';

/// The GPS routes this phone keeps: how many, whether a backup takes
/// them, and deleting them all.
class GpsSection extends ConsumerWidget {
  const GpsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final count = ref.watch(routeCountProvider).value ?? 0;
    final prefs = ref.watch(gpsPrefsProvider).value;
    return SettingsGroup(
      label: l10n.gpsRoutesTitle,
      children: [
        SwitchTile(
          key: const Key('settings_routes_backup'),
          icon: Icons.route_outlined,
          color: c.ac,
          tint: c.acl,
          title: l10n.gpsRoutesInBackup,
          subtitle: l10n.gpsRoutesInBackupHint,
          value: prefs?.routesInBackup ?? false,
          onChanged: (on) async {
            final current = await ref.read(gpsPrefsProvider.future);
            await ref
                .read(gpsPrefsProvider.notifier)
                .save(current.copyWith(routesInBackup: on));
          },
        ),
        Dimmed(
          when: count == 0,
          child: SettingsTile(
            key: const Key('settings_delete_routes'),
            icon: Icons.wrong_location_outlined,
            color: c.rd,
            tint: c.rdl,
            title: l10n.gpsDeleteRoutes,
            subtitle: l10n.gpsRoutesHint(count),
            onTap: count == 0 ? null : () => _delete(context, ref),
          ),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.gpsDeleteRoutes),
        content: Text(l10n.gpsDeleteRoutesBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            key: const Key('confirm_delete_routes'),
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: c.rd),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await ref.read(cardioRouteRepositoryProvider).deleteAll();
    // The row under it says there are no routes left: no notice.
    ref.invalidate(routeCountProvider);
  }
}
