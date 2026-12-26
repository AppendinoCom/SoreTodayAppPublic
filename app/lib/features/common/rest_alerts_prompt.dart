import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/notification_permission.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/rest/rest_alerts_offer.dart';
import '../../l10n/generated/app_localizations.dart';

/// Offers rest-timer alerts once per device, at a calm moment: one line of
/// why, then the system's question only if the lifter wants it. "Not now"
/// is an answer too; the offer does not come back either way.
Future<void> offerRestAlerts(BuildContext context, WidgetRef ref) async {
  final settings = ref.read(settingsRepositoryProvider);
  final permission = ref.read(notificationPermissionProvider);
  final prefs = await ref.read(prefsProvider.future);
  final wasAsked = (await settings.all())[restAlertsAskedKey] == true;
  if (wasAsked || !prefs.timerEnabled) return;
  final offer = shouldOfferRestAlerts(
    wasAsked: wasAsked,
    timerEnabled: prefs.timerEnabled,
    isGranted: await permission.isGranted(),
  );
  if (!offer) {
    await settings.put(restAlertsAskedKey, true);
    return;
  }
  if (!context.mounted) return;
  final wants = await showDialog<bool>(
    context: context,
    builder: (context) => const _RestAlertsDialog(),
  );
  await settings.put(restAlertsAskedKey, true);
  if (wants ?? false) await permission.request();
}

class _RestAlertsDialog extends StatelessWidget {
  const _RestAlertsDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      key: const ValueKey('rest_alerts_offer'),
      title: Text(l10n.restAlertsTitle),
      content: Text(l10n.restAlertsBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.restAlertsLater),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.restAlertsAllow),
        ),
      ],
    );
  }
}
