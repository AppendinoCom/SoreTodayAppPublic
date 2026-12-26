import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/settings/focus_switch.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../settings_widgets.dart';
import 'focus_sheet.dart';

/// The *App focus* row of Profile, under Account in both focuses
/// (docs/APP_FOCUS.md 5.1, K1): what the app is for now; a tap opens the
/// focus sheet.
class AppFocusRow extends ConsumerWidget {
  const AppFocusRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final outcome = focusOutcome(
      focus: prefs.focus,
      wellnessEnabled: prefs.wellness.enabled,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: SettingsCard(
        children: [
          SettingsTile(
            key: const Key('settings_app_focus'),
            icon: Icons.swap_horiz_rounded,
            color: c.ex,
            tint: c.exl,
            title: l10n.fcRow,
            subtitle: focusOutcomeLabel(l10n, outcome),
            onTap: () => showFocusSheet(context),
          ),
        ],
      ),
    );
  }
}

/// *Workouts*, *Workouts + Wellness* or *Wellness*.
String focusOutcomeLabel(AppLocalizations l10n, FocusOutcome outcome) =>
    switch (outcome) {
      FocusOutcome.workouts => l10n.fcWorkouts,
      FocusOutcome.workoutsAndWellness => l10n.fcWorkoutsAndWellness,
      FocusOutcome.wellness => l10n.fcWellness,
    };
