import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/wellness_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/option_sheet.dart';
import '../settings_widgets.dart';

/// The group *Training* of Profile → Wellness (READINESS_PLAN.md §11.9):
/// whether Readiness adjusts the training, and whether the day's change
/// is asked for or applied on its own.
class WellnessTrainingGroup extends ConsumerWidget {
  const WellnessTrainingGroup({required this.prefs, super.key});

  final WellnessPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final auto = prefs.readinessApplies == ReadinessApplies.auto;
    return SettingsGroup(
      label: l10n.wlGroupTraining,
      children: [
        SwitchTile(
          key: const Key('settings_wellness_adjusts'),
          icon: Icons.tune_rounded,
          color: c.am,
          tint: c.aml,
          title: l10n.rdAdjusts,
          subtitle: l10n.rdAdjustsHint,
          value: prefs.readinessAdjusts,
          onChanged: (on) => ref
              .read(prefsProvider.notifier)
              .set(WellnessPrefs.keyReadinessAdjusts, on),
        ),
        // Dimmed, not hidden, while Readiness does not adjust: the choice
        // is kept for when it does again.
        Dimmed(
          when: !prefs.readinessAdjusts,
          child: SettingsTile(
            key: const Key('settings_wellness_applies'),
            icon: Icons.check_rounded,
            color: c.acd,
            tint: c.acl,
            title: l10n.rdApplies,
            subtitle: auto ? l10n.rdAppliesAutoHint : null,
            value: auto ? l10n.rdAppliesAuto : l10n.rdAppliesAsk,
            onTap: prefs.readinessAdjusts ? () => _pick(context, ref) : null,
          ),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showOptionSheet<ReadinessApplies>(
      context,
      title: l10n.rdApplies,
      subtitle: l10n.rdAppliesSheetBody,
      selected: {prefs.readinessApplies},
      groups: [
        SheetOptionGroup([
          SheetOption(
            ReadinessApplies.ask,
            l10n.rdAppliesAsk,
            detail: l10n.rdAppliesAskBody,
          ),
          SheetOption(
            ReadinessApplies.auto,
            l10n.rdAppliesAuto,
            detail: l10n.rdAppliesAutoBody,
          ),
        ]),
      ],
    );
    final choice = picked?.firstOrNull;
    if (choice == null) return;
    await ref
        .read(prefsProvider.notifier)
        .set(WellnessPrefs.keyReadinessApplies, choice.name);
  }
}
