import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/cardio_providers.dart';
import '../../domain/cardio/cardio_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cardio/cardio_settings_sheet.dart';
import 'settings_widgets.dart';

/// The Cardio row's line: the weekly target and the kinds of cardio
/// that make it, "90 min a week · after lifting + standalone".
String cardioSettingsSubtitle(AppLocalizations l10n, CardioPrefs prefs) {
  if (!prefs.plansCardio) return l10n.cardioSettingsRowNone;
  final shapes = switch ((prefs.afterLifting.on, prefs.standalone.on)) {
    (true, true) => l10n.cardioShapesBoth,
    (true, false) => l10n.cardioShapesAfter,
    _ => l10n.cardioShapesStandalone,
  };
  return l10n.cardioSettingsRowSubtitle(prefs.weeklyMinutes, shapes);
}

/// The way to the cardio settings from the Profile tab: the same sheet the
/// Cardio page opens.
class CardioSettingsRow extends ConsumerWidget {
  const CardioSettingsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(cardioPrefsProvider).value;
    return SettingsTile(
      key: const Key('settings_cardio'),
      icon: Icons.directions_run_rounded,
      color: c.gr,
      tint: c.grl,
      title: l10n.cardioTitle,
      subtitle: prefs == null ? null : cardioSettingsSubtitle(l10n, prefs),
      onTap: () => showCardioSettingsSheet(context),
    );
  }
}
