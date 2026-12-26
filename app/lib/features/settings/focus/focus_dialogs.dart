import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

/// Asks before Wellness focus hides the Workouts and Progress tabs, and
/// says plainly that nothing is deleted (docs/APP_FOCUS.md P3). `true`
/// once the lifter switches.
Future<bool> confirmWellnessFocus(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('focus_confirm'),
      title: Text(l10n.fcConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.fcConfirmBody),
          const SizedBox(height: 10),
          Text(
            l10n.fcConfirmNothingDeleted,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          key: const Key('focus_confirm_switch'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.fcSwitch),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// Refuses Wellness focus while a workout is in progress: it lives in the
/// tabs that would be hidden (P5). `true` when the lifter asks to open
/// it.
Future<bool> refuseWhileWorkoutRuns(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final open = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('focus_refused'),
      title: Text(l10n.fcBusyTitle),
      content: Text(l10n.fcBusyBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.fcBusyClose),
        ),
        TextButton(
          key: const Key('focus_refused_open'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.fcBusyOpen),
        ),
      ],
    ),
  );
  return open ?? false;
}
