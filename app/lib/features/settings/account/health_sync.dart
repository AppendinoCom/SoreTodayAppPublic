import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/proposal_day.dart' show healthStoreName;
import '../settings_widgets.dart';
import 'account_controller.dart';
import 'account_sheets.dart';

/// The lifter's choice whether health data goes to the account
/// (docs/WELLNESS.md 1.7): off until it is turned on here or in the
/// question after signing in.
class HealthSyncTile extends ConsumerWidget {
  const HealthSyncTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SwitchTile(
      key: const ValueKey('account_health_sync'),
      icon: Icons.favorite_border_rounded,
      title: l10n.accountHealthSync,
      subtitle: l10n.accountHealthSyncCovers,
      value: ref.watch(accountControllerProvider.select((s) => s.sendsHealth)),
      onChanged: (sends) {
        unawaited(
          ref
              .read(accountControllerProvider.notifier)
              .setSendsHealth(sends: sends),
        );
        if (!sends) unawaited(_showStopped(context));
      },
    );
  }
}

/// Asks once after signing in whether health data goes to the account;
/// closing the question means no. Does nothing when nobody signed in or
/// the lifter has answered before.
Future<void> askHealthSync(BuildContext context, WidgetRef ref) async {
  final account = ref.read(accountControllerProvider.notifier);
  if (!await account.takeHealthQuestion() || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final sends = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => AccountSheet(
      title: l10n.accountHealthAskTitle,
      body: l10n.accountHealthAskBody(healthStoreName(l10n)),
      children: [
        FilledButton(
          key: const ValueKey('health_sync_yes'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.accountHealthSync),
        ),
        const SizedBox(height: 4),
        TextButton(
          key: const ValueKey('health_sync_no'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.accountHealthAskNo),
        ),
      ],
    ),
  );
  unawaited(account.setSendsHealth(sends: sends ?? false));
}

/// Says after turning it off what stays in the account and how to delete
/// it.
Future<void> _showStopped(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  builder: (sheet) {
    final l10n = AppLocalizations.of(sheet);
    return AccountSheet(
      title: l10n.accountHealthOffTitle,
      body: l10n.accountHealthOffBody,
      children: [
        FilledButton(
          key: const ValueKey('health_sync_off_done'),
          onPressed: () => Navigator.of(sheet).pop(),
          child: Text(l10n.settingsDataDone),
        ),
        const SizedBox(height: 4),
        TextButton(
          key: const ValueKey('health_sync_off_settings'),
          onPressed: () {
            Navigator.of(sheet).pop();
            context.push(wellnessSettingsRoute);
          },
          child: Text(l10n.accountHealthOffOpen),
        ),
      ],
    );
  },
);
